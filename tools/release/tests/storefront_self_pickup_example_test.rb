require "json"
require "minitest/autorun"

class StorefrontSelfPickupExampleTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  EXAMPLES = File.join(
    ROOT,
    "releases/release2/flows/trade/patterns/storefront/v1/examples"
  )

  def setup
    @quote = load_example("on_select_self_pickup.json")
    @init = load_example("init_self_pickup.json")
    @confirmation = load_example("on_confirm_self_pickup.json")
  end

  def test_quote_advertises_modes_before_init_selects_self_pickup
    quoted = performance_attributes(@quote)
    selected = performance_attributes(@init)

    refute quoted.key?("performanceMode")
    refute quoted.key?("fulfillingLocationId")
    assert_includes quoted.fetch("supportedPerformanceModes"), "DELIVERY"
    assert_includes quoted.fetch("supportedPerformanceModes"), "SELF_PICKUP"
    assert_equal "SELF_PICKUP", selected.fetch("performanceMode")
    assert_equal "LOC-COFFEE-SUDIRMAN", selected.fetch("fulfillingLocationId")
    refute selected.key?("stops")
  end

  def test_pickup_quotes_have_no_seller_delivery_charge
    [@quote, @confirmation].each do |example|
      consideration = example.dig(
        "message", "contract", "consideration", 0, "considerationAttributes"
      )
      breakup = consideration.fetch("breakup")

      refute_includes breakup.map { |line| line.fetch("type") }, "DELIVERY_CHARGE"
      assert_equal breakup.sum { |line| line.fetch("amount") },
                   consideration.fetch("totalAmount")
    end
  end

  def test_confirmation_issues_pickup_code_without_delivery_fields
    attributes = performance_attributes(@confirmation)
    selected = performance_attributes(@init)

    assert_equal "SELF_PICKUP", attributes.fetch("performanceMode")
    assert_equal selected.fetch("fulfillingLocationId"),
                 attributes.fetch("fulfillingLocationId")
    assert_equal "PU-482930", attributes.fetch("selfPickupCode")
    refute attributes.key?("deliveryOtp")
    refute attributes.key?("stops")
  end

  private

  def load_example(name)
    JSON.parse(File.read(File.join(EXAMPLES, name)))
  end

  def performance_attributes(example)
    example.dig(
      "message", "contract", "performance", 0, "performanceAttributes"
    )
  end
end
