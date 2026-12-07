#!/usr/bin/env ruby

require "json"
require "optparse"
require "pathname"
require "yaml"

module IonTaxonomyRuntimeData
  TAXONOMY_REF_PATTERN = %r{\Aion://taxonomy/[a-z0-9][a-z0-9.-]*/[A-Za-z0-9][A-Za-z0-9._-]*\z}
  REQUIRED_FIELDS = %w[taxonomyRef displayName owner sourceVersion status sourceUrl sourceCommit license].freeze
  ALLOWED_STATUSES = %w[approved deprecated].freeze

  module_function

  def build(release_root)
    root = Pathname.new(File.expand_path(release_root))
    source = root.join("schema/registries/taxonomies.yaml")
    errors = []
    document = YAML.safe_load(source.read, aliases: true)
    unless document.is_a?(Hash)
      return [source, {}, ["#{relative(root, source)}: registry must be an object"]]
    end

    release = document["release"]
    expected_release = root.basename.to_s.delete_prefix("release").to_i
    errors << "#{relative(root, source)}: schemaVersion must be 1" unless document["schemaVersion"] == 1
    errors << "#{relative(root, source)}: release must be #{expected_release}" unless release == expected_release

    entries = document["taxonomies"]
    unless entries.is_a?(Array)
      return [source, {}, errors + ["#{relative(root, source)}: taxonomies must be an array"]]
    end

    seen = {}
    runtime_entries = {}
    entries.each_with_index do |entry, index|
      location = "#{relative(root, source)}: taxonomies[#{index}]"
      unless entry.is_a?(Hash)
        errors << "#{location} must be an object"
        next
      end

      missing = REQUIRED_FIELDS.reject { |field| entry.key?(field) }
      errors << "#{location} missing #{missing.join(', ')}" unless missing.empty?
      taxonomy_ref = entry["taxonomyRef"]
      unless taxonomy_ref.is_a?(String) && taxonomy_ref.match?(TAXONOMY_REF_PATTERN)
        errors << "#{location}.taxonomyRef must use ion://taxonomy/{owner}/{version}"
        next
      end
      errors << "duplicate taxonomyRef: #{taxonomy_ref}" if seen[taxonomy_ref]
      seen[taxonomy_ref] = true

      status = entry["status"]
      errors << "#{location}.status must be approved or deprecated" unless ALLOWED_STATUSES.include?(status)
      errors << "#{location}.sourceUrl must be an HTTPS URL" unless entry["sourceUrl"].is_a?(String) && entry["sourceUrl"].start_with?("https://")
      errors << "#{location}.sourceCommit must be a 40-character lowercase SHA" unless entry["sourceCommit"].to_s.match?(/\A[0-9a-f]{40}\z/)
      license = entry["license"]
      unless license.is_a?(Hash) && license["name"].is_a?(String) && !license["name"].empty? &&
             license["url"].is_a?(String) && license["url"].start_with?("https://")
        errors << "#{location}.license must contain name and HTTPS url"
      end

      runtime_entries[taxonomy_ref] = entry
    end

    runtime_data = {
      "ion" => {
        "release#{release}" => {
          "taxonomy_registry" => runtime_entries.sort.to_h
        }
      }
    }
    [source, runtime_data, errors]
  rescue Errno::ENOENT => e
    [Pathname.new(e.message), {}, ["taxonomy registry is missing: #{e.message}"]]
  rescue Psych::SyntaxError => e
    [source, {}, ["#{relative(root, source)}: #{e.message.lines.first.strip}"]]
  end

  def sync(release_root, write: false, out: $stdout)
    root = Pathname.new(File.expand_path(release_root))
    _source, runtime_data, errors = build(root)
    target = root.join("rules/data/data.json")
    rendered = JSON.pretty_generate(runtime_data) + "\n"
    if errors.empty? && write
      target.dirname.mkpath
      target.write(rendered)
      out.puts "generated #{target}"
    elsif errors.empty? && !target.file?
      errors << "generated taxonomy runtime data is missing: #{target}"
    elsif errors.empty? && target.read != rendered
      errors << "generated taxonomy runtime data is stale: #{target}; run tools/release/generate_taxonomy_runtime_data.rb --write #{release_root}"
    elsif errors.empty?
      out.puts "generated taxonomy runtime data is current: #{target}"
    end
    [target, runtime_data, errors]
  end

  def relative(root, path)
    Pathname.new(path).relative_path_from(root).to_s
  rescue ArgumentError
    path.to_s
  end
end

if $PROGRAM_NAME == __FILE__
  warn "generate_taxonomy_runtime_data.rb is deprecated; use generate_release_runtime_data.rb"
  require_relative "generate_release_runtime_data"
  options = { write: false }
  OptionParser.new do |parser|
    parser.on("--write", "Write rules/data/data.json") { options[:write] = true }
  end.parse!(ARGV)
  release_root = ARGV.fetch(0, "releases/release2")
  _target, _runtime_data, errors = IonReleaseRuntimeData.sync(release_root, write: options[:write])
  unless errors.empty?
    errors.each { |failure| warn "ERROR: #{failure}" }
    exit 1
  end
end
