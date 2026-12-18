#!/usr/bin/env ruby

require "open3"
require "optparse"
require "pathname"
require "yaml"

module IonReleaseTag
  module_function

  def validate(release_root, repository_root:, expected_commit: nil)
    repository_root = Pathname.new(repository_root).expand_path
    release_root = Pathname.new(release_root).expand_path
    manifest = YAML.safe_load(release_root.join("release.yaml").read, aliases: true)
    errors = []
    tag = manifest["name"].to_s

    errors << "release manifest must be published before tagging" unless manifest["status"] == "published"
    errors << "release tag must match the release directory name" unless tag == release_root.basename.to_s
    return errors unless errors.empty?

    type, type_error, type_status = git(repository_root, "cat-file", "-t", "refs/tags/#{tag}")
    unless type_status.success?
      errors << "annotated release tag does not exist: #{tag}#{type_error.empty? ? '' : " (#{type_error})"}"
      return errors
    end
    errors << "release tag must be annotated: #{tag}" unless type == "tag"

    commit, commit_error, commit_status = git(repository_root, "rev-parse", "refs/tags/#{tag}^{commit}")
    unless commit_status.success?
      errors << "cannot resolve release tag commit: #{tag}#{commit_error.empty? ? '' : " (#{commit_error})"}"
      return errors
    end
    if expected_commit && commit != expected_commit
      errors << "release tag #{tag} resolves to #{commit}, expected #{expected_commit}"
    end

    relative_release = release_root.relative_path_from(repository_root).to_s
    _output, diff_error, diff_status = git(repository_root, "diff", "--quiet", tag, "--", relative_release)
    if diff_status.exitstatus == 1
      errors << "tagged release directory differs from the current immutable directory: #{relative_release}"
    elsif !diff_status.success?
      errors << "cannot compare tagged release directory: #{diff_error}"
    end

    errors
  rescue Errno::ENOENT, Psych::SyntaxError, KeyError, ArgumentError => e
    [e.message.lines.first.strip]
  end

  def git(repository_root, *arguments)
    stdout, stderr, status = Open3.capture3("git", *arguments, chdir: repository_root.to_s)
    [stdout.strip, stderr.strip, status]
  end
end

if $PROGRAM_NAME == __FILE__
  options = {}
  OptionParser.new do |parser|
    parser.on("--expected-commit SHA", "Require the tag to resolve to this publication commit") do |sha|
      options[:expected_commit] = sha
    end
  end.parse!(ARGV)

  release_root = Pathname.new(File.expand_path(ARGV.fetch(0)))
  repository_root = Pathname.new(File.expand_path("../..", release_root))
  errors = IonReleaseTag.validate(release_root, repository_root: repository_root, **options)
  if errors.empty?
    puts "validated annotated release tag: #{release_root.basename}"
  else
    warn "release tag validation failed with #{errors.length} error(s):"
    errors.each { |error| warn "- #{error}" }
    exit 1
  end
end
