#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class TradeOfferMechanicsTest < Minitest::Test
  EXAMPLES = {
    "promotion-discount.json" => ["DISCOUNT", "discount"],
    "promotion-flash-sale.json" => ["FLASH_SALE", "discount"],
    "promotion-buy-x-get-y.json" => ["BUY_X_GET_Y", "buyXGetY"],
    "promotion-bundle.json" => ["BUNDLE", "bundle"],
    "promotion-cashback.json" => ["CASHBACK", "cashback"],
    "promotion-voucher.json" => ["VOUCHER", "voucher"],
    "promotion-free-delivery.json" => ["FREE_DELIVERY", "freeDelivery"]
  }.freeze

  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
    @pack = @root.join("releases/release2/schema/extension/trade/TradeOffer/v1")
    @schema = YAML.safe_load(@pack.join("attributes.yaml").read, aliases: true)
  end

  def test_promotion_mechanics_allows_exactly_one_named_group
    mechanics = @schema.dig("components", "schemas", "PromotionMechanics")

    assert_equal false, mechanics.fetch("additionalProperties")
    assert_equal 1, mechanics.fetch("minProperties")
    assert_equal 1, mechanics.fetch("maxProperties")
    assert_equal EXAMPLES.values.map(&:last).uniq.sort, mechanics.fetch("properties").keys.sort
  end

  def test_mechanics_requires_offer_type
    offer = @schema.dig("components", "schemas", "IONTradeOffer")
    condition = offer.fetch("allOf").find do |entry|
      entry.dig("if", "required") == ["mechanics"]
    end

    refute_nil condition
    assert_equal ["offerType"], condition.dig("then", "required")
  end

  def test_each_promotion_example_uses_its_offer_type_selected_group
    EXAMPLES.each do |file, (offer_type, group)|
      example = JSON.parse(@pack.join("examples", file).read)

      assert_equal offer_type, example.fetch("offerType"), file
      assert_equal [group], example.fetch("mechanics").keys, file
      assert example.key?("price"), "#{file} must reuse the inherited price"
    end
  end

  def test_bundle_uses_inherited_price_instead_of_a_duplicate_bundle_price
    bundle = JSON.parse(@pack.join("examples/promotion-bundle.json").read)

    assert bundle.key?("price")
    refute bundle.dig("mechanics", "bundle").key?("bundlePrice")
    assert_operator bundle.dig("mechanics", "bundle", "components").length, :>=, 2
  end
end
