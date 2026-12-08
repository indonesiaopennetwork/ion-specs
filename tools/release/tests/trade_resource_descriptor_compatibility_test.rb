#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class TradeResourceDescriptorCompatibilityTest < Minitest::Test
  PATTERNS = %w[
    business-procurement digital-goods live-commerce made-to-order
    marketplace-inhouse marketplace-listed online-food-delivery storefront
  ].freeze

  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
  end

  def test_trade_resource_does_not_duplicate_beckn_descriptor_text
    path = @root.join("releases/release2/schema/extension/trade/TradeResource/v1/attributes.yaml")
    document = YAML.safe_load(path.read, aliases: true)
    properties = document.dig("components", "schemas", "IONTradeResource", "properties")

    refute properties.key?("name")
    refute properties.key?("shortDesc")
  end

  def test_catalog_patterns_require_beckn_descriptor_name
    PATTERNS.each do |pattern|
      path = @root.join("releases/release2/flows/trade/patterns", pattern, "v1/pattern.yaml")
      source = path.read

      assert_includes source, "message.catalogs[].resources[].descriptor.name", pattern
      refute_includes source, "resources[].resourceAttributes.name", pattern
      refute_includes source, "resources[].resourceAttributes.shortDesc", pattern
    end
  end

  def test_variant_flow_example_uses_descriptor_strings_only
    path = @root.join("releases/release2/flows/trade/patterns/storefront/v1/examples/catalog_publish_VARIANTS.json")
    example = JSON.parse(path.read)

    example.fetch("message").fetch("catalogs").each do |catalog|
      catalog.fetch("resources", []).each do |resource|
        assert_kind_of String, resource.dig("descriptor", "name")
        assert_kind_of String, resource.dig("descriptor", "shortDesc")
        refute resource.fetch("resourceAttributes").key?("name")
        refute resource.fetch("resourceAttributes").key?("shortDesc")
      end
    end
  end
end
