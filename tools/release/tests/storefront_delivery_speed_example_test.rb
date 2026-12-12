require "json"
require "minitest/autorun"
require "yaml"

class StorefrontDeliverySpeedExampleTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  EXAMPLE = File.join(
    ROOT,
    "releases/release2/flows/trade/patterns/storefront/v1/examples/on_select_delivery_speed.json"
  )
  TRADE_SCHEMA = File.join(
    ROOT,
    "releases/release2/schema/extension/trade/TradePerformance/v1/attributes.yaml"
  )
  LOGISTICS_SCHEMA = File.join(
    ROOT,
    "releases/release2/schema/extension/logistics/LogisticsOffer/v1/attributes.yaml"
  )

  def test_trade_and_logistics_service_level_enums_are_aligned
    trade = YAML.safe_load(File.read(TRADE_SCHEMA), aliases: true)
    logistics = YAML.safe_load(File.read(LOGISTICS_SCHEMA), aliases: true)

    trade_enum = trade.dig(
      "components", "schemas", "IONTradePerformance", "properties",
      "serviceLevel", "enum"
    )
    logistics_enum = logistics.dig(
      "components", "schemas", "ServiceDefinition", "properties",
      "serviceLevel", "enum"
    )

    assert_equal logistics_enum, trade_enum
  end

  def test_on_select_returns_distinct_delivery_speed_options_for_same_commitment
    payload = JSON.parse(File.read(EXAMPLE))
    performances = payload.dig("message", "contract", "performance")

    assert_equal 2, performances.length
    assert_equal 2, performances.map { |performance| performance.fetch("id") }.uniq.length
    assert performances.all? { |performance| performance.fetch("commitmentIds") == ["LINE-DELIVERY-SPEED-001"] }

    attributes = performances.map { |performance| performance.fetch("performanceAttributes") }
    assert attributes.all? { |entry| entry.fetch("supportedPerformanceModes") == ["DELIVERY"] }
    refute attributes.any? { |entry| entry.key?("performanceMode") }
    assert_equal ["EXPRESS", "STANDARD"], attributes.map { |entry| entry.fetch("serviceLevel") }.sort
    assert_equal ["PT24H", "PT2H"], attributes.map { |entry| entry.dig("sla", "min") }.sort
  end
end
