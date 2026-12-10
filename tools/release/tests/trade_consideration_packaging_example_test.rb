require "json"
require "minitest/autorun"

class TradeConsiderationPackagingExampleTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  EXAMPLE = File.join(
    ROOT,
    "releases/release2/schema/extension/trade/TradeConsideration/v1/examples/pizza-order-breakup.json"
  )

  def test_pizza_order_includes_packaging_fee_in_total
    consideration = JSON.parse(File.read(EXAMPLE))
    breakup = consideration.fetch("breakup")
    packaging = breakup.find { |line| line.fetch("type") == "PACKING_CHARGE" }

    refute_nil packaging
    assert_equal "Biaya Kemasan", packaging.fetch("title")
    assert_equal 5000, packaging.fetch("amount")
    assert_equal breakup.sum { |line| line.fetch("amount") },
                 consideration.fetch("totalAmount")
  end
end
