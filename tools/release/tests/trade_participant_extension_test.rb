#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class TradeParticipantExtensionTest < Minitest::Test
  PARTICIPANT_EXTENSION_REF = "https://schema.ion.id/release2/schema/common/ParticipantExtension/v1/attributes.yaml#/components/schemas/ParticipantExtension"
  VENDORED_ATTRIBUTES_REF = "https://schema.ion.id/release2/schema/vendored/beckn/schemas/Attributes/2.0/attributes.yaml#/components/schemas/Attributes"
  PACKS = {
    "TradeProvider" => ["IONTradeProvider", "merchant-provider.json"],
    "TradeResource" => ["IONTradeResource", "electronics-smartphone.json"],
    "TradeOffer" => ["IONTradeOffer", "electronics-offer.json"]
  }.freeze

  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
  end

  def test_common_participant_extension_refines_vendored_attributes
    common = YAML.safe_load(@root.join("releases/release2/schema/common/ParticipantExtension/v1/attributes.yaml").read, aliases: true)
    attributes = common.dig("components", "schemas", "ParticipantExtension")

    assert_equal ["@context", "@type"], attributes.fetch("required")
    assert_equal true, attributes.fetch("additionalProperties")
    assert_equal VENDORED_ATTRIBUTES_REF, attributes.dig("allOf", 0, "$ref")
  end

  def test_each_trade_pack_exposes_one_optional_core_attributes_object
    PACKS.each do |pack, (schema_name, example_name)|
      directory = @root.join("releases/release2/schema/extension/trade", pack, "v1")
      document = YAML.safe_load(directory.join("attributes.yaml").read, aliases: true)
      schema = document.dig("components", "schemas", schema_name)
      extension = schema.dig("properties", "participantExtension")

      refute_nil extension, "#{pack} must define participantExtension"
      assert_equal PARTICIPANT_EXTENSION_REF, extension.dig("allOf", 0, "$ref")
      refute_includes schema.fetch("required", []), "participantExtension"

      example = JSON.parse(directory.join("examples", example_name).read)
      participant_extension = example.fetch("participantExtension")
      assert participant_extension.fetch("@context").start_with?("https://")
      refute_empty participant_extension.fetch("@type")
    end
  end
end
