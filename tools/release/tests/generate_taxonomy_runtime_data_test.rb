#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../generate_taxonomy_runtime_data"

class GenerateTaxonomyRuntimeDataTest < Minitest::Test
  def test_builds_release_owned_runtime_data
    Dir.mktmpdir do |temporary|
      release = File.join(temporary, "release2")
      write_registry(release)

      _source, data, errors = IonTaxonomyRuntimeData.build(release)

      assert_empty errors
      entry = data.dig("ion", "release2", "taxonomy_registry", "ion://taxonomy/shopify-product/2026-08")
      assert_equal "approved", entry["status"]
      assert_equal "MIT", entry.dig("license", "name")
    end
  end

  def test_rejects_malformed_reference
    Dir.mktmpdir do |temporary|
      release = File.join(temporary, "release2")
      write_registry(release, reference: "ion://policy/taxonomy.shopify.2026-08")

      _source, _data, errors = IonTaxonomyRuntimeData.build(release)

      assert errors.any? { |error| error.include?("must use ion://taxonomy/{owner}/{version}") }
    end
  end

  private

  def write_registry(release, reference: "ion://taxonomy/shopify-product/2026-08")
    directory = File.join(release, "schema", "registries")
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "taxonomies.yaml"), <<~YAML)
      schemaVersion: 1
      release: 2
      name: Test registry
      taxonomies:
      - taxonomyRef: #{reference}
        displayName: Shopify Standard Product Taxonomy
        owner: Shopify
        sourceVersion: '2026-08'
        status: approved
        sourceUrl: https://example.test/releases/v2026-08
        sourceCommit: 2e9aa2e9b882383952c63d212add13eb80f46cf9
        license: {name: MIT, url: 'https://example.test/LICENSE'}
        supersededBy: null
    YAML
  end
end
