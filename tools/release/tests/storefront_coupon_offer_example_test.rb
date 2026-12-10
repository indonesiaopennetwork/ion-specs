require "json"
require "minitest/autorun"

class StorefrontCouponOfferExampleTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  EXAMPLES = File.join(
    ROOT,
    "releases/release2/flows/trade/patterns/storefront/v1/examples"
  )

  def setup
    @catalog = JSON.parse(File.read(File.join(EXAMPLES, "catalog_publish_coupon.json")))
    @quote = JSON.parse(File.read(File.join(EXAMPLES, "on_select_coupon.json")))
  end

  def test_catalog_publishes_coupon_as_voucher_mechanics
    offer = @catalog.dig("message", "catalogs", 0, "offers", 0)
    attributes = offer.fetch("offerAttributes")
    voucher = attributes.dig("mechanics", "voucher")

    assert_equal "VOUCHER", attributes.fetch("offerType")
    assert_equal "HEMAT20", voucher.fetch("code")
    assert_equal({"type" => "PERCENT", "value" => 20, "cap" => 25000},
                 voucher.fetch("discount"))
    assert_equal 75000, voucher.fetch("minBasketAmount")
    assert_equal "beckn:TimePeriod", attributes.dig("validity", "@type")
    assert attributes.dig("validity", "schema:startDate")
    assert attributes.dig("validity", "schema:endDate")
  end

  def test_on_select_applies_coupon_once_and_reconciles_total
    offer_id = @catalog.dig("message", "catalogs", 0, "offers", 0, "id")
    commitment = @quote.dig("message", "contract", "commitments", 0)
    consideration = @quote.dig(
      "message", "contract", "consideration", 0, "considerationAttributes"
    )
    breakup = consideration.fetch("breakup")
    discount = breakup.find { |line| line.fetch("type") == "DISCOUNT" }
    voucher = consideration.fetch("appliedVouchers").fetch(0)

    assert_equal offer_id, commitment.dig("offer", "id")
    assert_equal(-20000, discount.fetch("amount"))
    assert_equal "HEMAT20", voucher.fetch("code")
    assert_equal 20000, voucher.fetch("discountAmount")
    assert_equal breakup.sum { |line| line.fetch("amount") },
                 consideration.fetch("totalAmount")
  end
end
