#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class TradeParticipantExtensionTest < Minitest::Test
  PACKS = {
    "TradeProvider" => ["IONTradeProvider", "merchant-provider.json"],
    "TradeResource" => ["IONTradeResource", "electronics-smartphone.json"],
    "TradeOffer" => ["IONTradeOffer", "electronics-offer.json"]
  }.freeze

  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
  end

  def test_each_trade_pack_exposes_one_optional_inline_opaque_object
    PACKS.each do |pack, (schema_name, example_name)|
      directory = @root.join("releases/release2/schema/extension/trade", pack, "v1")
      document = YAML.safe_load(directory.join("attributes.yaml").read, aliases: true)
      schema = document.dig("components", "schemas", schema_name)
      extension = schema.dig("properties", "participantExtension")

      refute_nil extension, "#{pack} must define participantExtension"
      assert_equal "object", extension.fetch("type")
      assert_equal true, extension.fetch("additionalProperties")
      refute extension.key?("properties")
      refute extension.key?("required")
      refute extension.key?("minProperties")
      refute extension.key?("maxProperties")
      refute extension.key?("allOf")
      refute_includes schema.fetch("required", []), "participantExtension"

      example = JSON.parse(directory.join("examples", example_name).read)
      participant_extension = example.fetch("participantExtension")
      assert_instance_of Hash, participant_extension
      refute_empty participant_extension
      refute participant_extension.key?("@context")
      refute participant_extension.key?("@type")
    end
  end
end
