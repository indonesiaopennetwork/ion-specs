#!/usr/bin/env ruby

require "fileutils"
require "json"
require "minitest/autorun"
require "tmpdir"
require_relative "../validate_policy_applicability"

class ValidatePolicyApplicabilityTest < Minitest::Test
  def test_accepts_registered_policy_and_crc_mapping
    with_repository do |root, release|
      write_policy_registry(root)
      write_applicability(release)

      _, errors = IonPolicyApplicability.validate(release, repository_root: root)

      assert_empty errors
    end
  end

  def test_rejects_unknown_policy_and_invalid_crc
    with_repository do |root, release|
      write_policy_registry(root)
      write_applicability(release, policy_ref: "ion://policy/return.unknown", crc: "electronics")

      _, errors = IonPolicyApplicability.validate(release, repository_root: root)

      assert errors.any? { |error| error.include?("not in policies/registry.json") }
      assert errors.any? { |error| error.include?("non-empty array of TRC-* codes") }
    end
  end

  def test_requires_legacy_categories_to_be_preserved_exactly
    with_repository do |root, release|
      write_policy_registry(root)
      write_applicability(release, categories: ["fashion"])

      _, errors = IonPolicyApplicability.validate(release, repository_root: root)

      assert errors.any? { |error| error.include?("exactly preserve") }
    end
  end

  private

  def with_repository
    Dir.mktmpdir do |root|
      release = File.join(root, "releases", "release2")
      FileUtils.mkdir_p(File.join(release, "schema", "registries"))
      FileUtils.mkdir_p(File.join(root, "policies"))
      yield root, release
    end
  end

  def write_policy_registry(root)
    registry = {
      "policies" => [{
        "iri" => "ion://policy/return.standard.7d",
        "applicableCategories" => ["fashion", "electronics"]
      }]
    }
    File.write(File.join(root, "policies", "registry.json"), JSON.pretty_generate(registry))
  end

  def write_applicability(release, policy_ref: "ion://policy/return.standard.7d", crc: "TRC-fashion", categories: ["fashion", "electronics"])
    File.write(File.join(release, "schema", "registries", "policy-applicability.yaml"), <<~YAML)
      schemaVersion: 1
      release: 2
      name: Test policy applicability
      policies:
      - policyRef: #{policy_ref}
        applicableCrcs: [#{crc}]
        sourceCategories: #{categories.inspect}
    YAML
  end
end
