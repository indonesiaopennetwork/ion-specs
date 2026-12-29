#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../generate_release_runtime_data"

class GenerateReleaseRuntimeDataTest < Minitest::Test
  def test_combines_taxonomy_and_tag_policy_data
    Dir.mktmpdir do |root|
      release = File.join(root, "releases", "release2")
      write_taxonomy(root)
      write_tag(root)

      _sources, data, errors = IonReleaseRuntimeData.build(release)

      assert_empty errors
      taxonomy = data.dig("ion", "release2", "taxonomy_registry", "ion://policy/taxonomy/example-1")
      assert_equal "approved", taxonomy["status"]
      assert_equal "MIT", taxonomy.dig("license", "name")
      tag = data.dig("ion", "release2", "tag_registry", "ion://policy/tag.best-seller")
      assert_equal 30, tag["maxValidityDays"]
      assert_equal "SAME_CRC", tag["comparisonScope"]
    end
  end

  private

  def write_taxonomy(root)
    directory = File.join(root, "policies", "taxonomy", "v1")
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "example-1.yaml"), <<~YAML)
      iri: ion://policy/taxonomy/example-1
      version: 1.0.0
      category: TAXONOMY
      status: approved
      displayText: {id: Contoh, en: Example}
      displayName: Example
      owner: Example
      sourceVersion: '1'
      sourceUrl: https://example.test/1
      sourceCommit: 2e9aa2e9b882383952c63d212add13eb80f46cf9
      license: {name: MIT, url: 'https://example.test/LICENSE'}
      supersededBy: null
    YAML
  end

  def write_tag(root)
    directory = File.join(root, "policies", "tag", "v1")
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "best-seller.yaml"), <<~YAML)
      iri: ion://policy/tag.best-seller
      version: 1.0.0
      status: draft
      category: TAG
      displayText: {id: Produk terlaris, en: Best seller}
      definition: {id: Sepuluh teratas, en: Top ten}
      maxValidityDays: 30
      comparisonScope: SAME_CRC
      sellerAttested: true
      verifiedByIon: false
    YAML
  end
end
