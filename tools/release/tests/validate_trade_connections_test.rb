#!/usr/bin/env ruby

require "fileutils"
require "json"
require "minitest/autorun"
require "open3"
require "tmpdir"
require "yaml"

class ValidateTradeConnectionsTest < Minitest::Test
  SCRIPT = File.expand_path("../validate_trade_connections.rb", __dir__)

  def test_schema_pack_groups_map_to_release_directories
    Dir.mktmpdir do |root|
      build_release(root)
      %w[schema/common/Payment/v1 schema/core/reconcile/v1 schema/extension/trade/TradeContract/v1].each do |path|
        FileUtils.mkdir_p(File.join(root, path))
      end
      write_pattern(root, "common" => ["Payment/v1"], "core" => ["reconcile/v1"], "trade" => ["TradeContract/v1"])

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_missing_core_schema_pack_is_reported_under_schema_core
    Dir.mktmpdir do |root|
      build_release(root)
      write_pattern(root, "core" => ["reconcile/v2"])

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "schema pack does not exist: schema/core/reconcile/v2"
    end
  end

  def test_transaction_example_rejects_reconciliation_extension
    Dir.mktmpdir do |root|
      build_release(root)
      write_example(root, "init", "ion:IONSettlementReconciliation")

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "init settlementAttributes must use ion:IONPayment"
    end
  end

  def test_examples_use_action_specific_settlement_extensions
    Dir.mktmpdir do |root|
      build_release(root)
      write_example(root, "init", "ion:IONPayment")
      write_example(root, "reconcile", "ion:IONSettlementReconciliation")

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_transaction_payment_requires_lifecycle_account_allocations
    Dir.mktmpdir do |root|
      build_release(root)
      write_example(root, "init", "ion:IONPayment", accounts: [], commission: 2670)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "init IONPayment must carry the BAP settlement account"
    end
  end

  def test_init_without_commission_does_not_require_bap_account
    Dir.mktmpdir do |root|
      build_release(root)
      write_example(root, "init", "ion:IONPayment", accounts: [])

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_allocations_and_refund_must_add_up_to_amount
    Dir.mktmpdir do |root|
      build_release(root)
      accounts = [
        { "holderRole" => "BAP", "allocationFor" => "BAP", "allocatedAmount" => 4500 },
        { "holderRole" => "BPP", "allocationFor" => "BPP", "allocatedAmount" => 172_000 }
      ]
      write_example(root, "on_cancel", "ion:IONPayment", accounts: accounts, amount: 232_000, refund: 55_000)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "allocations plus refund.refundAmount (231500) must equal amount (232000)"
    end
  end

  def test_allocations_and_refund_that_add_up_pass
    Dir.mktmpdir do |root|
      build_release(root)
      accounts = [
        { "holderRole" => "BAP", "allocationFor" => "BAP", "allocatedAmount" => 4500 },
        { "holderRole" => "BPP", "allocationFor" => "BPP", "allocatedAmount" => 172_000 }
      ]
      write_example(root, "on_cancel", "ion:IONPayment", accounts: accounts, amount: 232_000, refund: 55_500)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_ofd_cancellation_matrix_resolves_policy_and_state_boundary
    Dir.mktmpdir do |root|
      build_release(root)
      write_ofd_cancellation_matrix(root)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_ofd_cancellation_rejects_success_at_preparing
    Dir.mktmpdir do |root|
      build_release(root)
      write_ofd_cancellation_matrix(root, preparing_allowed: true)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "PREPARING must reject cancellation with POL_CANCELLATION_NOT_ALLOWED and no contract body"
    end
  end

  def test_ofd_cancellation_rejects_refund_that_disagrees_with_policy_fee
    Dir.mktmpdir do |root|
      build_release(root)
      write_ofd_cancellation_matrix(root, incorrect_refund: true)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "refund.refundAmount must equal payment amount minus cancellation fee"
    end
  end

  def test_ofd_handover_matrix_links_failures_and_refund_events
    Dir.mktmpdir do |root|
      build_release(root)
      write_ofd_cancellation_matrix(root)
      write_ofd_handover_matrix(root)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      assert status.success?, output
    end
  end

  def test_ofd_temporary_handover_requires_reattempt_time
    Dir.mktmpdir do |root|
      build_release(root)
      write_ofd_cancellation_matrix(root)
      write_ofd_handover_matrix(root, missing_reattempt_at: true)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "DELIVERY_ATTEMPT_FAILED must identify REATTEMPT or RESCHEDULE and reattemptAt"
    end
  end

  def test_variant_example_references_must_resolve
    Dir.mktmpdir do |root|
      build_release(root)
      directory = File.join(root, "flows/trade/variants/sample/v1")
      FileUtils.mkdir_p(directory)
      variant = {
        "patternName" => "sample",
        "status" => "ready",
        "implementationRole" => "reference",
        "implementationMaturity" => "reference",
        "examples" => { "sample" => ["flows/trade/variants/sample/v1/examples/missing.json"] }
      }
      File.write(File.join(directory, "variant.yaml"), variant.to_yaml)

      output, status = Open3.capture2e("ruby", SCRIPT, root)
      refute status.success?
      assert_includes output, "example target does not exist: flows/trade/variants/sample/v1/examples/missing.json"
    end
  end

  private

  def build_release(root)
    FileUtils.mkdir_p(File.join(root, "errors"))
    FileUtils.mkdir_p(File.join(root, "policies"))
    File.write(File.join(root, "release.yaml"), "publicBaseUrl: https://schema.ion.id/release1/\n")
    File.write(File.join(root, "errors/trade.yaml"), "[]\n")
    File.write(File.join(root, "errors/registry.json"), %({"errors": []}\n))
    File.write(File.join(root, "policies/registry.json"), %({"policies": []}\n))
  end

  def write_pattern(root, schema_packs)
    directory = File.join(root, "flows/trade/patterns/sample/v1")
    FileUtils.mkdir_p(directory)
    pattern = {
      "patternName" => "sample",
      "status" => "ready",
      "implementationRole" => "reference",
      "implementationMaturity" => "reference",
      "phases" => { "phase1" => { "steps" => [{ "step" => "reconcile", "schemaPacks" => schema_packs }] } }
    }
    File.write(File.join(directory, "pattern.yaml"), pattern.to_yaml)
  end

  def write_example(root, action, extension_type, accounts: nil, commission: nil, amount: nil, refund: nil)
    directory = File.join(root, "flows/trade/patterns/sample/v1/examples")
    FileUtils.mkdir_p(directory)
    if accounts.nil? && extension_type == "ion:IONPayment"
      roles = action == "init" ? %w[BAP] : %w[BAP BPP]
      accounts = roles.map do |role|
        { "holderRole" => role, "allocationFor" => role, "allocatedAmount" => 1 }
      end
    end
    settlement_attributes = { "@type" => extension_type }
    settlement_attributes["settlementAccounts"] = accounts unless accounts.nil?
    settlement_attributes["amount"] = amount unless amount.nil?
    settlement_attributes["refund"] = { "refundAmount" => refund } unless refund.nil?
    contract = {
      "settlements" => [
        { "settlementAttributes" => settlement_attributes }
      ]
    }
    unless commission.nil?
      contract["consideration"] = [
        { "considerationAttributes" => { "buyerFinderFee" => { "feeAmount" => commission } } }
      ]
    end
    example = {
      "context" => { "action" => action },
      "message" => { "contract" => contract }
    }
    File.write(File.join(directory, "#{action}.json"), JSON.pretty_generate(example))
  end

  def write_ofd_cancellation_matrix(root, preparing_allowed: false, incorrect_refund: false)
    directory = File.join(root, "flows/trade/patterns/online-food-delivery/v1/examples")
    FileUtils.mkdir_p(directory)
    cases = [
      ["planned-preview", "PLANNED", true, true],
      ["planned-commit", "PLANNED", false, true],
      ["preparing-preview", "PREPARING", true, preparing_allowed],
      ["ready-commit", "READY", false, false]
    ]
    cases.each do |name, state, preview, allowed|
      context = {
        "action" => "cancel",
        "transactionId" => "ofd-cancel-test",
        "messageId" => name
      }
      context["try"] = true if preview
      contract = {
        "id" => "ORDER-1",
        "commitments" => [
          {
            "id" => "L01",
            "offer" => {
              "offerAttributes" => {
                "policies" => {
                  "cancellation" => {
                    "policyRef" => "ion://policy/cancel.mto.nofee-before-prepare"
                  }
                }
              }
            }
          }
        ],
        "performance" => [
          {
            "id" => "PERF-1",
            "commitmentIds" => ["L01"],
            "status" => { "code" => state }
          }
        ],
        "contractAttributes" => {
          "cancellation" => {
            "reason" => { "code" => "CHANGE_OF_MIND" }
          }
        }
      }
      request = { "context" => context, "message" => { "contract" => contract } }
      response_context = context.merge("action" => "on_cancel")
      refund_amount = incorrect_refund && name == "planned-preview" ? 90 : 100
      bpp_allocation = 100 - refund_amount
      response = if allowed
                   {
                     "context" => response_context,
                     "message" => {
                       "contract" => {
                         "status" => { "code" => "CANCELLED" },
                         "consideration" => [
                           { "considerationAttributes" => { "breakup" => [] } }
                         ],
                         "settlements" => [
                           {
                             "settlementAttributes" => {
                               "@type" => "ion:IONPayment",
                               "status" => "REFUNDED",
                               "amount" => 100,
                               "refund" => {
                                 "refundAmount" => refund_amount,
                                 "refundMethod" => "REFUND_TO_ORIGINAL"
                               },
                               "settlementAccounts" => [
                                 { "holderRole" => "BAP", "allocationFor" => "BAP", "allocatedAmount" => 0 },
                                 { "holderRole" => "BPP", "allocationFor" => "BPP", "allocatedAmount" => bpp_allocation }
                               ]
                             }
                           }
                         ]
                       }
                     }
                   }
                 else
                   {
                     "context" => response_context,
                     "error" => { "code" => "POL_CANCELLATION_NOT_ALLOWED", "message" => "window closed" }
                   }
                 end
      File.write(File.join(directory, "cancel_#{name}.json"), JSON.pretty_generate(request))
      File.write(File.join(directory, "on_cancel_#{name}.json"), JSON.pretty_generate(response))
    end
  end

  def write_ofd_handover_matrix(root, missing_reattempt_at: false)
    directory = File.join(root, "flows/trade/patterns/online-food-delivery/v1/examples")
    FileUtils.mkdir_p(directory)
    cases = [
      ["DELIVERY_ATTEMPT_FAILED", "DELIVERY", true],
      ["DELIVERY_FAILED", "DELIVERY", false],
      ["PICKUP_ATTEMPT_FAILED", "SELF_PICKUP", true],
      ["PICKUP_FAILED", "SELF_PICKUP", false]
    ]
    cases.each do |state, channel, temporary|
      attempt = {
        "id" => "#{state}-1",
        "channel" => channel,
        "attemptNumber" => 1,
        "attemptedAt" => "2026-12-16T10:00:00Z",
        "outcome" => temporary ? "FAILED" : (channel == "SELF_PICKUP" ? "EXPIRED" : "FAILED"),
        "verificationResult" => "FAILED",
        "reasonCode" => channel == "SELF_PICKUP" ? "PICKUP_WINDOW_EXPIRED" : "RECIPIENT_UNAVAILABLE",
        "nextAction" => temporary ? "REATTEMPT" : "REFUND"
      }
      unless !temporary || (missing_reattempt_at && state == "DELIVERY_ATTEMPT_FAILED")
        attempt["reattemptAt"] = "2026-12-16T10:30:00Z"
      end
      settlements = []
      unless temporary
        refund_event_id = "REFUND-#{state}"
        attempt["financialEffect"] = {
          "type" => "REFUND",
          "status" => "INITIATED",
          "settlementId" => "SETTLEMENT-1",
          "refundEventId" => refund_event_id
        }
        settlements << {
          "id" => "SETTLEMENT-1",
          "settlementAttributes" => {
            "@type" => "ion:IONPayment",
            "amount" => 100,
            "settlementAccounts" => [
              { "holderRole" => "BAP", "allocationFor" => "BAP", "allocatedAmount" => 0 },
              { "holderRole" => "BPP", "allocationFor" => "BPP", "allocatedAmount" => 100 }
            ],
            "refundEvents" => [
              {
                "id" => refund_event_id,
                "amount" => 100,
                "currency" => "IDR",
                "reason" => "DELIVERY_FAILED",
                "status" => "INITIATED"
              }
            ]
          }
        }
      end
      document = {
        "context" => { "action" => "on_status", "messageId" => state },
        "message" => {
          "contract" => {
            "performance" => [
              {
                "id" => "PERF-1",
                "status" => { "code" => state },
                "performanceAttributes" => { "handoverAttempts" => [attempt] }
              }
            ],
            "settlements" => settlements
          }
        }
      }
      File.write(File.join(directory, "on_status_#{state}.json"), JSON.pretty_generate(document))
    end
  end
end
