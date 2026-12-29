#!/usr/bin/env ruby

require "open3"
require "optparse"
require "pathname"
require "date"
require "time"
require "yaml"

module IonReleaseImmutability
  module_function

  def published_release_paths(releases_root)
    published_paths(release_statuses(releases_root))
  end

  def release_statuses(releases_root)
    root = Pathname.new(File.expand_path(releases_root))
    manifest_paths(root).each_with_object({}) do |manifest_path, result|
      manifest = YAML.safe_load(File.read(manifest_path), aliases: true)
      release_path = Pathname.new(manifest_path).dirname.relative_path_from(root.parent).to_s
      result[release_path] = manifest["status"]
    end
  end

  def release_statuses_at_ref(repository_root, releases_root, ref)
    releases_path = Pathname.new(File.expand_path(releases_root)).relative_path_from(Pathname.new(repository_root)).to_s
    stdout, stderr, status = Open3.capture3(
      "git", "ls-tree", "-r", "--name-only", ref, "--", releases_path,
      chdir: repository_root
    )
    raise ArgumentError, stderr.strip unless status.success?

    stdout.lines.map(&:strip).grep(%r{\A#{Regexp.escape(releases_path)}/release[1-9][0-9]*/release\.yaml\z}).to_h do |manifest_path|
      body, show_error, show_status = Open3.capture3("git", "show", "#{ref}:#{manifest_path}", chdir: repository_root)
      raise ArgumentError, show_error.strip unless show_status.success?
      manifest = YAML.safe_load(body, aliases: true)
      [File.dirname(manifest_path), manifest["status"]]
    end
  end

  def published_paths(statuses)
    statuses.select { |_, status| status == "published" }.keys.sort
  end

  def validate_transitions(base_statuses, current_statuses, authorized_retractions: [])
    errors = current_statuses.each_with_object([]) do |(release_path, status), result|
      next unless status == "published"
      next if %w[draft published].include?(base_statuses[release_path])

      result << "published release must transition from an existing draft: #{release_path}"
    end

    base_statuses.each do |release_path, status|
      next unless status == "published" && current_statuses[release_path] == "draft"
      next if authorized_retractions.include?(release_path)

      errors << "published release may return to draft only through an authorized retraction: #{release_path}"
    end
    errors
  end

  def authorized_retractions(releases_root, base_statuses, current_statuses)
    path = Pathname.new(releases_root).join("publication-retractions.yaml")
    return [[], []] unless path.file?

    data = YAML.safe_load(File.read(path), permitted_classes: [Date, Time], aliases: true)
    errors = []
    unless data.is_a?(Hash) && data.keys.sort == %w[retractions schemaVersion]
      return [[], ["publication retraction ledger must contain only schemaVersion and retractions"]]
    end
    errors << "publication retraction ledger schemaVersion must be 1" unless data["schemaVersion"] == 1
    entries = data["retractions"]
    return [[], errors << "publication retractions must be an array"] unless entries.is_a?(Array)

    authorized = []
    entries.each_with_index do |entry, index|
      label = "publication retraction #{index}"
      required = %w[release publicationCommit publishedAt retractedAt reason announcementMade]
      unless entry.is_a?(Hash)
        errors << "#{label} must be an object"
        next
      end
      missing = required.reject { |field| entry.key?(field) }
      extra = entry.keys - required
      errors << "#{label} missing: #{missing.join(', ')}" unless missing.empty?
      errors << "#{label} has unknown fields: #{extra.join(', ')}" unless extra.empty?

      release = entry["release"]
      release_path = "releases/#{release}"
      errors << "#{label} release must be a release name" unless release.to_s.match?(/\Arelease[1-9][0-9]*\z/)
      errors << "#{label} publicationCommit must be a 40-character commit" unless entry["publicationCommit"].to_s.match?(/\A[0-9a-f]{40}\z/)
      %w[publishedAt retractedAt].each do |field|
        begin
          Time.iso8601(entry[field].to_s)
        rescue ArgumentError
          errors << "#{label} #{field} must be an ISO 8601 date-time"
        end
      end
      errors << "#{label} reason must not be empty" if entry["reason"].to_s.strip.empty?
      errors << "#{label} announcementMade must be false" unless entry["announcementMade"] == false
      transition = base_statuses[release_path] == "published" && current_statuses[release_path] == "draft"
      authorized << release_path if transition && errors.none? { |error| error.start_with?(label) }
    end
    duplicates = authorized.group_by(&:itself).select { |_, values| values.length > 1 }.keys
    duplicates.each { |release_path| errors << "duplicate publication retraction: #{release_path}" }
    [authorized.uniq, errors]
  rescue Psych::SyntaxError => e
    [[], ["invalid publication retraction ledger: #{e.message.lines.first.strip}"]]
  end

  def manifest_paths(root)
    return [] unless root.directory?

    root.children
      .select { |path| path.directory? && path.basename.to_s.match?(/\Arelease[1-9][0-9]*\z/) }
      .map { |path| path.join("release.yaml") }
      .select(&:file?)
      .map(&:to_s)
      .sort
  end

  def validate(published_paths, changed_paths)
    published_paths.flat_map do |release_path|
      changed_paths
        .select { |path| path == release_path || path.start_with?("#{release_path}/") }
        .map { |path| "published release is immutable: #{path}" }
    end.uniq.sort
  end
end

if $PROGRAM_NAME == __FILE__
  options = { against: nil }
  OptionParser.new do |parser|
    parser.on("--against REF", "Also compare the working tree with a Git ref") { |value| options[:against] = value }
  end.parse!(ARGV)
  releases_root = ARGV.fetch(0, "releases")
  repository_root = Pathname.new(File.expand_path("../..", __dir__))
  releases_path = repository_root.join(releases_root)
  baseline_ref = options[:against] || "HEAD"

  begin
    current_statuses = IonReleaseImmutability.release_statuses(releases_path)
    baseline_statuses = IonReleaseImmutability.release_statuses_at_ref(
      repository_root.to_s,
      releases_path.to_s,
      baseline_ref
    )
  rescue ArgumentError, Psych::SyntaxError => e
    warn "published release immutability validation failed: #{e.message}"
    exit 2
  end

  authorized_retractions, retraction_errors = IonReleaseImmutability.authorized_retractions(
    releases_path,
    baseline_statuses,
    current_statuses
  )
  published = IonReleaseImmutability.published_paths(baseline_statuses) - authorized_retractions

  commands = [["git", "status", "--porcelain", "--untracked-files=all", "--", *published]]
  commands << ["git", "diff", "--name-only", baseline_ref, "--", *published] if !published.empty?
  changed = commands.flat_map do |command|
    next [] if published.empty?
    stdout, stderr, status = Open3.capture3(*command, chdir: repository_root.to_s)
    unless status.success?
      warn stderr
      exit 2
    end
    if command[1] == "status"
      stdout.lines.map { |line| line.sub(/\A.. /, "").strip }
    else
      stdout.lines.map(&:strip)
    end
  end.reject(&:empty?).uniq

  errors = retraction_errors
  errors.concat(IonReleaseImmutability.validate(published, changed))
  errors.concat(
    IonReleaseImmutability.validate_transitions(
      baseline_statuses,
      current_statuses,
      authorized_retractions: authorized_retractions
    )
  )
  if errors.empty?
    puts "published release immutability validation passed against #{baseline_ref}"
  else
    warn "published release immutability validation failed:"
    errors.each { |error| warn "- #{error}" }
    exit 1
  end
end
