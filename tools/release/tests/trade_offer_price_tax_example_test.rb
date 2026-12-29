#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"

class TradeOfferPriceTaxExampleTest < Minitest::Test
  def setup
    root = Pathname.new(File.expand_path("../../..", __dir__))
    path = root.join(
      "releases/release2/schema/extension/trade/TradeOffer/v1/docs/examples/catalog-publish-price-tax-discount.json"
    )
    @example = JSON.parse(path.read)
    @offer = @example.fetch("message").fetch("catalogs").fetch(0).fetch("offers").fetch(0)
  end

  def test_offer_connects_price_components_to_consideration_breakup
    price = @offer.fetch("offerAttributes").fetch("price")
    consideration = @offer.fetch("considerations").fetch(0).fetch("considerationAttributes")

    assert_equal "ion:IONTradeOffer", @offer.dig("offerAttributes", "@type")
    assert_equal "ion:IONTradeConsideration", consideration.fetch("@type")
    assert_equal price.fetch("currency"), consideration.fetch("currency")
    assert_equal price.fetch("value"), consideration.fetch("totalAmount")

    components = price.fetch("components")
    assert_equal %w[UNIT DISCOUNT], components.map { |component| component.fetch("type") }
    assert components.all? { |component| component.fetch("currency") == price.fetch("currency") }
    assert_equal price.fetch("value"), components.sum { |component| component.fetch("value") }

    breakup = consideration.fetch("breakup")
    assert_equal %w[BASE_PRICE DISCOUNT TAX], breakup.map { |line| line.fetch("type") }
    assert_equal consideration.fetch("totalAmount"), breakup.sum { |line| line.fetch("amount") }

    base_price = breakup.find { |line| line.fetch("type") == "BASE_PRICE" }.fetch("amount")
    discount = breakup.find { |line| line.fetch("type") == "DISCOUNT" }.fetch("amount")
    tax = breakup.find { |line| line.fetch("type") == "TAX" }
    tax_detail = tax.fetch("taxDetail")

    assert_equal tax_detail.fetch("taxableBase"), base_price + discount
    assert_equal tax.fetch("amount"), (tax_detail.fetch("taxableBase") * tax_detail.fetch("rate")).round
    assert_equal false, tax_detail.fetch("included")
  end

  def test_example_is_a_catalog_publish_message
    assert_equal "catalog/publish", @example.dig("context", "action")
    refute_empty @example.dig("message", "catalogs")
  end
end
