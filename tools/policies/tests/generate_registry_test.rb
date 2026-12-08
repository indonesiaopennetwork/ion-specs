#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../generate_registry"

class GeneratePolicyRegistryTest < Minitest::Test
  def test_builds_root_policy_registry
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "return", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "standard.yaml"), <<~YAML)
        iri: ion://policy/return.standard.7d
        version: 1.0.0
        status: ratified
        displayText:
          id: Pengembalian tujuh hari
          en: Seven day return
      YAML
      _, registry, errors = IonPolicyRegistry.build(root)
      assert_empty errors
      assert_equal 1, registry["totalPolicies"]
      assert_equal "ion://policy/{category}.{sector-or-scope}.{variant-name}", registry["_scheme"]
      assert_equal "ion://policy/taxonomy/{taxonomy-version}", registry.dig("_alternateSchemes", "TAXONOMY")
      assert_equal "trade", registry["policies"][0]["sector"]
      assert_equal "policies/return/v1/standard.yaml", registry["policies"][0]["docPath"]
    end
  end

  def test_duplicate_policy_iris_are_rejected
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "return", "v1")
      FileUtils.mkdir_p(policy_dir)
      2.times do |index|
        File.write(File.join(policy_dir, "#{index}.yaml"), <<~YAML)
          iri: ion://policy/return.standard.7d
          version: 1.0.0
          status: ratified
          displayText: { id: Tujuh hari }
        YAML
      end
      _, _, errors = IonPolicyRegistry.build(root)
      assert errors.any? { |error| error.include?("duplicate policy IRI") }
    end
  end

  def test_preserves_crc_applicability_for_new_policy_versions
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "return", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "electronics.yaml"), <<~YAML)
        iri: ion://policy/return.electronics.14d
        version: 2.0.0
        status: draft
        displayText: { id: Pengembalian elektronik }
        applicableCrcs: [TRC-electronics]
      YAML

      _, registry, errors = IonPolicyRegistry.build(root)

      assert_empty errors
      assert_equal ["TRC-electronics"], registry["policies"][0]["applicableCrcs"]
    end
  end

  def test_rejects_invalid_crc_applicability
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "return", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "electronics.yaml"), <<~YAML)
        iri: ion://policy/return.electronics.14d
        version: 2.0.0
        status: draft
        displayText: { id: Pengembalian elektronik }
        applicableCrcs: [electronics, electronics]
      YAML

      _, _, errors = IonPolicyRegistry.build(root)

      assert errors.any? { |error| error.include?("array of TRC-* codes") }
      assert errors.any? { |error| error.include?("must not contain duplicates") }
    end
  end

  def test_logistics_policy_requires_explicit_lifecycle_applicability_and_provenance
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "sla", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "standard.yaml"), <<~YAML)
        iri: ion://policy/sla.standard
        version: 1.0.0
        status: draft
        sector: logistics
        displayText: { id: SLA standar }
      YAML

      _, _, errors = IonPolicyRegistry.build(root)
      assert errors.any? { |error| error.include?("missing Logistics metadata") }
      assert errors.any? { |error| error.include?("applicableCategories must include logistics") }
      assert errors.any? { |error| error.include?("sourceProvenance") }
    end
  end

  def test_preserves_and_validates_tag_metadata
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "tag", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "best-seller.yaml"), <<~YAML)
        iri: ion://policy/tag.best-seller
        version: 1.0.0
        status: draft
        category: TAG
        displayText: { id: Produk terlaris, en: Best seller }
        definition: { id: Sepuluh teratas, en: Top ten }
        maxValidityDays: 30
        comparisonScope: SAME_CRC
        sellerAttested: true
        verifiedByIon: false
      YAML

      _, registry, errors = IonPolicyRegistry.build(root)

      assert_empty errors
      tag = registry["policies"].first
      assert_equal 30, tag["maxValidityDays"]
      assert_equal "SAME_CRC", tag["comparisonScope"]
      assert_equal false, tag["verifiedByIon"]
    end
  end

  def test_preserves_and_validates_settlement_terms
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "settlement", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "after-delivery-1d.yaml"), <<~YAML)
        iri: ion://policy/settlement.after-delivery.1d
        version: 1.0.0
        status: draft
        sector: trade
        category: SETTLEMENT
        displayText: { id: Penyelesaian satu hari, en: One-day settlement }
        settlementBasis: AFTER_DELIVERY
        settlementWindow: P1D
      YAML

      _, registry, errors = IonPolicyRegistry.build(root)

      assert_empty errors
      settlement = registry["policies"].first
      assert_equal "AFTER_DELIVERY", settlement["settlementBasis"]
      assert_equal "P1D", settlement["settlementWindow"]
    end
  end

  def test_preserves_and_validates_taxonomy_terms
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "taxonomy", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "example-1.yaml"), <<~YAML)
        iri: ion://policy/taxonomy/example-1
        version: 1.0.0
        status: approved
        category: TAXONOMY
        displayText: { id: Contoh, en: Example }
        displayName: Example Taxonomy
        owner: Example
        sourceVersion: '1'
        sourceUrl: https://example.test/releases/1
        sourceCommit: 2e9aa2e9b882383952c63d212add13eb80f46cf9
        license: { name: MIT, url: 'https://example.test/LICENSE' }
        supersededBy: null
      YAML

      _, registry, errors = IonPolicyRegistry.build(root)

      assert_empty errors
      taxonomy = registry["policies"].first
      assert_equal "Example Taxonomy", taxonomy["displayName"]
      assert_equal "MIT", taxonomy.dig("license", "name")
    end
  end

  def test_rejects_invalid_taxonomy_iri_without_prescribing_the_tail
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "taxonomy", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "invalid.yaml"), <<~YAML)
        iri: ion://policy/other/example-1
        version: 1.0.0
        status: approved
        category: TAXONOMY
        displayText: { id: Contoh }
        displayName: Example Taxonomy
        owner: Example
        sourceVersion: '1'
        sourceUrl: https://example.test/releases/1
        sourceCommit: 2e9aa2e9b882383952c63d212add13eb80f46cf9
        license: { name: MIT, url: 'https://example.test/LICENSE' }
        supersededBy: null
      YAML

      _, _, errors = IonPolicyRegistry.build(root)

      assert errors.any? { |error| error.include?("must start with ion://policy/taxonomy/") }
    end
  end

  def test_rejects_invalid_settlement_terms
    Dir.mktmpdir do |root|
      policy_dir = File.join(root, "policies", "settlement", "v1")
      FileUtils.mkdir_p(policy_dir)
      File.write(File.join(policy_dir, "invalid.yaml"), <<~YAML)
        iri: ion://policy/settlement.invalid
        version: 1.0.0
        status: draft
        category: SETTLEMENT
        displayText: { id: Penyelesaian tidak valid }
        settlementBasis: AFTER_PAYMENT
        settlementWindow: one-day
      YAML

      _, _, errors = IonPolicyRegistry.build(root)

      assert errors.any? { |error| error.include?("settlementBasis") }
      assert errors.any? { |error| error.include?("settlementWindow") }
    end
  end
end
