#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../generate_release_runtime_data"

class GenerateReleaseRuntimeDataTest < Minitest::Test
  def test_combines_taxonomy_and_tag_policy_data
    Dir.mktmpdir do |root|
      release = File.join(root, "releases", "release2")
      write_taxonomy(release)
      write_tag(root)

      _sources, data, errors = IonReleaseRuntimeData.build(release)

      assert_empty errors
      assert_equal "approved", data.dig("ion", "release2", "taxonomy_registry", "ion://taxonomy/example/1", "status")
      tag = data.dig("ion", "release2", "tag_registry", "ion://policy/tag.best-seller")
      assert_equal 30, tag["maxValidityDays"]
      assert_equal "SAME_CRC", tag["comparisonScope"]
    end
  end

  private

  def write_taxonomy(release)
    directory = File.join(release, "schema", "registries")
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "taxonomies.yaml"), <<~YAML)
      schemaVersion: 1
      release: 2
      taxonomies:
      - taxonomyRef: ion://taxonomy/example/1
        displayName: Example
        owner: Example
        sourceVersion: '1'
        status: approved
        sourceUrl: https://example.test/1
        sourceCommit: 2e9aa2e9b882383952c63d212add13eb80f46cf9
        license: {name: MIT, url: 'https://example.test/LICENSE'}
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
