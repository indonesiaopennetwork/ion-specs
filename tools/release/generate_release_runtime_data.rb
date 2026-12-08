#!/usr/bin/env ruby

require "json"
require "optparse"
require "pathname"
require_relative "../policies/generate_registry"

module IonReleaseRuntimeData
  module_function

  def build(release_root)
    root = Pathname.new(File.expand_path(release_root))
    repository_root = root.parent.parent
    policy_source, policy_registry, errors = IonPolicyRegistry.build(repository_root)

    release_key = "release#{root.basename.to_s.delete_prefix('release').to_i}"
    taxonomy_entries = policy_registry.fetch("policies", []).select { |policy| policy["category"] == "TAXONOMY" }.to_h do |policy|
      [policy.fetch("iri"), policy.slice("iri", "displayName", "owner", "sourceVersion", "status", "sourceUrl", "sourceCommit", "license", "supersededBy").merge("taxonomyRef" => policy.fetch("iri"))]
    end
    errors << "policies: at least one TAXONOMY policy is required" if taxonomy_entries.empty?
    tag_entries = policy_registry.fetch("policies", []).select { |policy| policy["category"] == "TAG" }.to_h do |policy|
      [policy.fetch("iri"), policy.slice("iri", "version", "status", "displayText", "definition", "maxValidityDays", "comparisonScope", "sellerAttested", "verifiedByIon")]
    end
    errors << "policies: at least one TAG policy is required" if tag_entries.empty?
    runtime_data = {
      "ion" => {
        release_key => {
          "taxonomy_registry" => taxonomy_entries.sort.to_h,
          "tag_registry" => tag_entries.sort.to_h
        }
      }
    }
    [[policy_source], runtime_data, errors]
  end

  def sync(release_root, write: false, out: $stdout)
    root = Pathname.new(File.expand_path(release_root))
    _sources, runtime_data, errors = build(root)
    target = root.join("rules/data/data.json")
    rendered = JSON.pretty_generate(runtime_data) + "\n"
    if errors.empty? && write
      target.dirname.mkpath
      target.write(rendered)
      out.puts "generated #{target}"
    elsif errors.empty? && !target.file?
      errors << "generated release runtime data is missing: #{target}"
    elsif errors.empty? && target.read != rendered
      errors << "generated release runtime data is stale: #{target}; run tools/release/generate_release_runtime_data.rb --write #{release_root}"
    elsif errors.empty?
      out.puts "generated release runtime data is current: #{target}"
    end
    [target, runtime_data, errors]
  end
end

if $PROGRAM_NAME == __FILE__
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
