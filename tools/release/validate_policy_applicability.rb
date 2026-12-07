#!/usr/bin/env ruby

require "json"
require "pathname"
require "yaml"

module IonPolicyApplicability
  CRC_PATTERN = /\ATRC-[a-z0-9]+(?:-[a-z0-9]+)*\z/

  module_function

  def validate(release_root, repository_root: nil)
    release = Pathname.new(File.expand_path(release_root))
    repository = Pathname.new(repository_root ? File.expand_path(repository_root) : release.parent.parent)
    source = release.join("schema/registries/policy-applicability.yaml")
    policy_registry = repository.join("policies/registry.json")
    errors = []
    document = YAML.safe_load(source.read, aliases: true)
    registered = JSON.parse(policy_registry.read).fetch("policies").to_h { |policy| [policy.fetch("iri"), policy] }

    unless document.is_a?(Hash)
      return [source, ["#{relative(release, source)}: registry must be an object"]]
    end
    expected_release = release.basename.to_s.delete_prefix("release").to_i
    errors << "#{relative(release, source)}: schemaVersion must be 1" unless document["schemaVersion"] == 1
    errors << "#{relative(release, source)}: release must be #{expected_release}" unless document["release"] == expected_release
    entries = document["policies"]
    return [source, errors + ["#{relative(release, source)}: policies must be an array"]] unless entries.is_a?(Array)

    seen = {}
    entries.each_with_index do |entry, index|
      location = "#{relative(release, source)}: policies[#{index}]"
      unless entry.is_a?(Hash)
        errors << "#{location} must be an object"
        next
      end
      policy_ref = entry["policyRef"]
      policy = registered[policy_ref]
      errors << "#{location}.policyRef is not in policies/registry.json: #{policy_ref.inspect}" unless policy
      errors << "duplicate policyRef: #{policy_ref}" if seen[policy_ref]
      seen[policy_ref] = true

      crcs = entry["applicableCrcs"]
      unless crcs.is_a?(Array) && !crcs.empty? && crcs.all? { |crc| crc.is_a?(String) && crc.match?(CRC_PATTERN) }
        errors << "#{location}.applicableCrcs must be a non-empty array of TRC-* codes"
      end
      errors << "#{location}.applicableCrcs must be sorted and unique" if crcs.is_a?(Array) && crcs != crcs.uniq.sort

      categories = entry["sourceCategories"]
      unless categories.is_a?(Array) && !categories.empty? && categories.all? { |category| category.is_a?(String) && !category.empty? }
        errors << "#{location}.sourceCategories must be a non-empty string array"
      end
      errors << "#{location}.sourceCategories must be unique" if categories.is_a?(Array) && categories.uniq.length != categories.length
      if policy && categories.is_a?(Array) && categories != policy.fetch("applicableCategories", [])
        errors << "#{location}.sourceCategories must exactly preserve the policy registry's applicableCategories"
      end
    end
    [source, errors]
  rescue Errno::ENOENT => e
    [source, ["policy applicability input is missing: #{e.message}"]]
  rescue Psych::SyntaxError, JSON::ParserError => e
    [source, ["policy applicability input is invalid: #{e.message.lines.first.strip}"]]
  end

  def relative(root, path)
    Pathname.new(path).relative_path_from(root).to_s
  rescue ArgumentError
    path.to_s
  end
end

if $PROGRAM_NAME == __FILE__
  release_root = ARGV.fetch(0, "releases/release2")
  _source, errors = IonPolicyApplicability.validate(release_root)
  if errors.empty?
    puts "policy CRC applicability is valid: #{release_root}"
  else
    errors.each { |failure| warn "ERROR: #{failure}" }
    exit 1
  end
end
