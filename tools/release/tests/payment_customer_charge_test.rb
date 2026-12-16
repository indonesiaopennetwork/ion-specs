#!/usr/bin/env ruby

require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class PaymentCustomerChargeTest < Minitest::Test
  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
    @pack = @root.join("releases/release2/schema/common/Payment/v1")
    @schema = YAML.safe_load(@pack.join("attributes.yaml").read, aliases: true)
    @example = JSON.parse(@pack.join("examples/cost-plus-customer-charge.json").read)
    @branch_rules = YAML.safe_load(
      @root.join("releases/release2/flows/trade/R2-branch-rules.yaml").read,
      aliases: true
    )
  end

  def test_customer_charge_is_structurally_excluded_from_network_value
    charge = @schema.dig("components", "schemas", "BAPCustomerCharge")

    assert_equal false, charge.fetch("additionalProperties")
    assert_equal true, charge.dig("properties", "excludedFromNetworkOrderValue", "const")
    assert_equal "BAP", charge.dig("properties", "collector", "const")
    assert_includes charge.fetch("required"), "excludedFromNetworkOrderValue"
    assert_includes charge.fetch("required"), "paymentReference"
    assert_includes charge.fetch("required"), "refundPolicy"
  end

  def test_example_keeps_customer_charge_outside_network_payment_amount
    charge = @example.fetch("customerCharges").first

    assert_equal 100_000, @example.fetch("amount")
    assert_equal 10_000, charge.fetch("amount")
    assert_equal true, charge.fetch("excludedFromNetworkOrderValue")
    assert_equal "BAP", charge.fetch("collector")
    assert_equal @example.fetch("gatewayRef"), charge.fetch("paymentReference")
  end

  def test_trade_rule_limits_customer_charges_to_cost_plus
    rule = @branch_rules.dig("branches", "cost-plus-customer-charge", "rule")

    assert_includes rule, "first appears authoritatively in the BAP's init"
    assert_includes rule, "contractAttributes.commercialModel is COST_PLUS"
    assert_includes rule, "must be absent for ALL_INCLUSIVE or an omitted model"
    assert_includes rule, "BPP preserves it in on_init"
    assert_includes rule, "excludedFromNetworkOrderValue true"
  end
end
