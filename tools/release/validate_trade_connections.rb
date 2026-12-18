#!/usr/bin/env ruby

require "date"
require "json"
require "optparse"
require "pathname"
require "yaml"

options = {}
OptionParser.new do |parser|
  parser.on("--repository-root PATH", "Repository root containing the shared policies directory") do |path|
    options[:repository_root] = path
  end
end.parse!(ARGV)

release_root = Pathname.new(File.expand_path(ARGV.fetch(0, "releases/release1")))
repository_root = Pathname.new(File.expand_path(options.fetch(:repository_root, File.expand_path("../..", __dir__))))
errors = []

unless release_root.directory?
  warn "release directory does not exist: #{release_root}"
  exit 2
end

load_document = lambda do |path|
  text = File.read(path).delete_prefix("\uFEFF")
  File.extname(path) == ".json" ? JSON.parse(text) : YAML.safe_load(text, permitted_classes: [Date, Time], aliases: true)
rescue JSON::ParserError, Psych::SyntaxError => e
  errors << "#{path}: parse error: #{e.message.lines.first.strip}"
  nil
end

repository_relative = ->(path) { Pathname.new(path).relative_path_from(repository_root).to_s }
relative = lambda do |path|
  pathname = Pathname.new(path)
  if pathname.to_s.start_with?("#{release_root}/")
    pathname.relative_path_from(release_root).to_s
  else
    repository_relative.call(pathname)
  end
end
manifest = load_document.call(release_root.join("release.yaml").to_s) || {}
public_base_url = manifest["publicBaseUrl"].to_s
policy_public_base_url = "https://schema.ion.id/policies/"
error_root = manifest.fetch("schemaVersion", 1) >= 2 ? repository_root : release_root
flow_root = manifest.fetch("schemaVersion", 1) >= 2 ? repository_root : release_root
flow_public_base_url = "https://schema.ion.id/flows/"

companion_flows_root = repository_root.join("examples", release_root.basename, "flows/trade")
flow_files = (
  Dir[flow_root.join("flows/trade/**/*.{yaml,yml,json}").to_s] +
  Dir[companion_flows_root.join("**/*.{yaml,yml,json}").to_s]
).uniq.sort
flow_documents = flow_files.to_h { |path| [path, load_document.call(path)] }

flow_documents.each do |path, document|
  next unless document.is_a?(Hash)
  next unless path.include?("/flows/trade/patterns/") || path.include?("/flows/trade/variants/")
  next unless %w[pattern.yaml variant.yaml profile.json].include?(File.basename(path))

  pattern_name = document["patternName"]
  primary = pattern_name == "storefront"
  expected_role = primary ? "primary" : "reference"
  expected_maturity = primary ? "implementation-ready" : "reference"
  errors << "#{relative.call(path)}: status must be ready" unless document["status"] == "ready"
  unless document["implementationRole"] == expected_role
    errors << "#{relative.call(path)}: implementationRole must be #{expected_role}"
  end
  unless document["implementationMaturity"] == expected_maturity
    errors << "#{relative.call(path)}: implementationMaturity must be #{expected_maturity}"
  end

  if document["examples"].is_a?(Hash)
    document["examples"].each_value do |references|
      Array(references).each do |reference|
        next unless reference.is_a?(String)

        target = if reference.start_with?("examples/")
                   repository_root.join(reference)
                 else
                   Pathname.new(File.expand_path(reference, File.dirname(path)))
                 end
        errors << "#{relative.call(path)}: example target does not exist: #{reference}" unless target.file?
      end
    end
  end
end

flow_documents.each do |path, document|
  next unless File.basename(path) == "profile.json" && document.is_a?(Hash)

  document.each do |key, value|
    next unless key.end_with?("File") && value.is_a?(String)
    target = Pathname.new(File.expand_path(value.split("#", 2).first, File.dirname(path)))
    errors << "#{relative.call(path)}: #{key} target does not exist: #{value}" unless target.file?
  end
  if document["performanceStateMachine"].is_a?(String)
    target = release_root.join(document["performanceStateMachine"].split("#", 2).first)
    errors << "#{relative.call(path)}: performanceStateMachine target does not exist" unless target.file?
  end
  if document.dig("policyRequirements", "policyIris")
    errors << "#{relative.call(path)}: policyRequirements.policyIris must contain concrete registry IRIs, not category placeholders"
  end
end

reconciliation_actions = %w[reconcile on_reconcile]
# True when any consideration in the message states a non-zero buyer finder fee.
commission_stated = nil
commission_stated = lambda do |value|
  case value
  when Hash
    fee = value["buyerFinderFee"]
    if fee.is_a?(Hash) && [fee["feeAmount"], fee["feeValue"]].any? { |v| v.is_a?(Numeric) && v.positive? }
      true
    else
      value.each_value.any? { |child| commission_stated.call(child) }
    end
  when Array
    value.any? { |child| commission_stated.call(child) }
  else
    false
  end
end
flow_documents.each do |path, document|
  next unless File.extname(path) == ".json" && document.is_a?(Hash)

  action = document.dig("context", "action")
  next unless action.is_a?(String)

  expected_type = if reconciliation_actions.include?(action)
                    "ion:IONSettlementReconciliation"
                  else
                    "ion:IONPayment"
                  end
  inspect_settlements = nil
  inspect_settlements = lambda do |value|
    case value
    when Hash
      attributes = value["settlementAttributes"]
      if attributes.is_a?(Hash) && attributes["@type"] != expected_type
        errors << "#{relative.call(path)}: #{action} settlementAttributes must use #{expected_type}, " \
                  "not #{attributes['@type'].inspect}"
      end
      if attributes.is_a?(Hash) && attributes["@type"] == "ion:IONPayment"
        accounts = Array(attributes["settlementAccounts"]).select { |entry| entry.is_a?(Hash) }
        # The BAP account is required only when the offers carry a buyer finder
        # fee (pattern.yaml conditionalFields); once present it must be allocated.
        bap_required = commission_stated.call(document) ||
                       accounts.any? { |entry| entry["holderRole"] == "BAP" }
        required_roles = []
        required_roles << "BAP" if bap_required
        required_roles << "BPP" unless action == "init"
        required_roles.each do |role|
          account = accounts.find { |entry| entry["holderRole"] == role }
          unless account && account["allocationFor"] == role && account["allocatedAmount"].is_a?(Numeric)
            errors << "#{relative.call(path)}: #{action} IONPayment must carry the #{role} " \
                      "settlement account with allocationFor #{role} and numeric allocatedAmount"
          end
        end
        if action == "init" && accounts.any? { |entry| entry["holderRole"] == "BPP" }
          errors << "#{relative.call(path)}: init must not carry the BPP settlement account before on_init"
        end
        # From on_init on: BAP allocation + BPP-side allocations + refund = amount.
        allocated = accounts.select { |entry| %w[BAP BPP].include?(entry["allocationFor"]) }
        amount = attributes["amount"]
        refund = attributes.dig("refund", "refundAmount") || 0
        if action != "init" && amount.is_a?(Numeric) && refund.is_a?(Numeric) && !allocated.empty? &&
           allocated.all? { |entry| entry["allocatedAmount"].is_a?(Numeric) }
          total = allocated.sum { |entry| entry["allocatedAmount"] } + refund
          if (total - amount).abs > 0.005
            errors << "#{relative.call(path)}: #{action} IONPayment allocations plus refund.refundAmount " \
                      "(#{total}) must equal amount (#{amount})"
          end
        end
      end
      value.each_value { |child| inspect_settlements.call(child) }
    when Array
      value.each { |child| inspect_settlements.call(child) }
    end
  end
  inspect_settlements.call(document)
end

policy_files = Dir[repository_root.join("policies/**/v1/**/*.yaml").to_s].reject { |path| File.basename(path) == "_schema.yaml" }.sort
source_iris = []
source_policies = {}
policy_files.each do |path|
  YAML.load_stream(File.read(path).delete_prefix("\uFEFF")).compact.each do |document|
    unless document.is_a?(Hash) && document["iri"]
      errors << "#{repository_relative.call(path)}: policy document has no iri"
      next
    end
    source_iris << document["iri"]
    source_policies[document["iri"]] ||= document
    errors << "#{repository_relative.call(path)}: missing displayText.id" unless document.dig("displayText", "id")
  end
rescue Psych::SyntaxError => e
  errors << "#{repository_relative.call(path)}: parse error: #{e.message.lines.first.strip}"
end
source_iris.group_by { |iri| iri }.select { |_, values| values.length > 1 }.each_key do |iri|
  errors << "duplicate policy IRI: #{iri}"
end

policy_registry = load_document.call(repository_root.join("policies/registry.json").to_s) || {}
registry_policies = policy_registry.fetch("policies", [])
registry_iris = registry_policies.map { |entry| entry["iri"] }
(source_iris.uniq - registry_iris).each { |iri| errors << "policy missing from registry: #{iri}" }
(registry_iris - source_iris.uniq).each { |iri| errors << "registry policy has no source: #{iri}" }
registry_policies.each do |entry|
  path = repository_root.join(entry["docPath"].to_s)
  errors << "policy registry docPath does not exist: #{entry['docPath']}" unless path.file?
end

active_policy_refs = []
walk = nil
walk = lambda do |value, source|
  case value
  when Hash
    value.each do |key, child|
      if %w[policyIRI policyRef].include?(key) && child.is_a?(String) && child.start_with?("ion://policy/")
        active_policy_refs << [source, child]
      end
      if %w[schemaPacks schemaPacksRequired].include?(key) && child.is_a?(Hash)
        child.each do |group, packs|
          Array(packs).each do |pack|
            prefix = case group
                     when "common" then "schema/common"
                     when "core" then "schema/core"
                     else "schema/extension/#{group}"
                     end
            target = release_root.join(prefix, pack.to_s)
            errors << "#{relative.call(source)}: schema pack does not exist: #{prefix}/#{pack}" unless target.directory?
          end
        end
      end
      walk.call(child, source)
    end
  when Array
    value.each { |child| walk.call(child, source) }
  when String
    if value.start_with?("https://schema.ion.id/")
      if value.start_with?(policy_public_base_url)
        target = repository_root.join(value.delete_prefix("https://schema.ion.id/").split("#", 2).first)
        errors << "#{relative.call(source)}: policy URL target does not exist: #{value}" unless target.exist?
      elsif value.start_with?(public_base_url)
        target = release_root.join(value.delete_prefix(public_base_url).split("#", 2).first)
        errors << "#{relative.call(source)}: release URL target does not exist: #{value}" unless target.exist?
      else
        errors << "#{relative.call(source)}: non-release schema.ion.id URL: #{value}"
      end
    end
  end
end
flow_documents.each { |path, document| walk.call(document, path) if document }
active_policy_refs.each do |path, iri|
  errors << "#{relative.call(path)}: policy reference is not registered: #{iri}" unless registry_iris.include?(iri)
end

ofd_examples_root = companion_flows_root.join("patterns/online-food-delivery/v1")
unless ofd_examples_root.directory?
  ofd_examples_root = flow_root.join("flows/trade/patterns/online-food-delivery/v1/examples")
end
if ofd_examples_root.directory?
  ofd_cancel_documents = flow_documents.select do |path, document|
    path.start_with?(ofd_examples_root.to_s) && document.is_a?(Hash) &&
      %w[cancel on_cancel].include?(document.dig("context", "action"))
  end
  message_key = lambda do |document|
    context = document.fetch("context", {})
    [context["transactionId"], context["messageId"]]
  end
  responses = ofd_cancel_documents.each_with_object({}) do |(path, document), index|
    index[message_key.call(document)] = [path, document] if document.dig("context", "action") == "on_cancel"
  end
  observed_states = []
  planned_outcomes = {}
  state_order = %w[PLANNED PREPARING READY DISPATCHED OUT_FOR_DELIVERY DELIVERED]

  ofd_cancel_documents.each do |request_path, request|
    next unless request.dig("context", "action") == "cancel"

    response_entry = responses[message_key.call(request)]
    unless response_entry
      errors << "#{relative.call(request_path)}: OFD cancellation example has no matching on_cancel response"
      next
    end
    response_path, response = response_entry
    if request.dig("context", "try") != response.dig("context", "try")
      errors << "#{relative.call(response_path)}: context.try must match its OFD cancel request"
    end

    contract = request.dig("message", "contract")
    unless contract.is_a?(Hash)
      errors << "#{relative.call(request_path)}: OFD cancel request must carry the current contract snapshot"
      next
    end
    commitments = Array(contract["commitments"])
    performances = Array(contract["performance"])
    states_for_request = []
    policies_for_request = []
    commitments.each do |commitment|
      commitment_id = commitment["id"]
      performance = performances.find { |entry| Array(entry["commitmentIds"]).include?(commitment_id) }
      unless performance
        errors << "#{relative.call(request_path)}: commitment #{commitment_id.inspect} has no related Performance"
        next
      end
      state = performance.dig("status", "code") || performance.dig("status", "descriptor", "code")
      states_for_request << state
      policy_ref = commitment.dig("offer", "offerAttributes", "policies", "cancellation", "policyRef")
      policy = source_policies[policy_ref]
      unless policy
        errors << "#{relative.call(request_path)}: cancellation policy does not resolve: #{policy_ref.inspect}"
        next
      end
      policies_for_request << policy
    end
    states_for_request.compact!
    states_for_request.uniq!
    if states_for_request.length != 1
      errors << "#{relative.call(request_path)}: OFD cancellation fixture must have one current related Performance state"
      next
    end
    state = states_for_request.first
    observed_states << state
    close_states = policies_for_request.map { |policy| policy["cancellationWindowCloses"] }.compact.uniq
    if close_states.length != 1 || !state_order.include?(state) || !state_order.include?(close_states.first)
      errors << "#{relative.call(request_path)}: cannot evaluate OFD cancellation state #{state.inspect} against #{close_states.inspect}"
      next
    end
    eligible = state_order.index(state) < state_order.index(close_states.first)
    response_contract = response.dig("message", "contract")

    unless eligible
      unless response_contract.nil? && response.dig("error", "code") == "POL_CANCELLATION_NOT_ALLOWED"
        errors << "#{relative.call(response_path)}: #{state} must reject cancellation with " \
                  "POL_CANCELLATION_NOT_ALLOWED and no contract body"
      end
      next
    end

    unless response_contract.is_a?(Hash) && response["error"].nil?
      errors << "#{relative.call(response_path)}: #{state} cancellation must return the projected or committed contract"
      next
    end
    cancellation_fees = Array(response_contract["consideration"]).flat_map do |consideration|
      Array(consideration.dig("considerationAttributes", "breakup"))
    end.select { |entry| entry["type"] == "CANCELLATION_FEE" }.sum { |entry| entry["amount"].to_f }
    policy_fees = policies_for_request.map { |policy| policy["cancellationFee"] }.compact
    expected_fee = policy_fees.sum do |fee|
      fee["type"] == "NONE" ? 0 : fee["value"].to_f
    end
    if (cancellation_fees - expected_fee).abs > 0.005
      errors << "#{relative.call(response_path)}: CANCELLATION_FEE total #{cancellation_fees} " \
                "does not match resolved policy fee #{expected_fee}"
    end
    payments = Array(response_contract["settlements"]).map do |settlement|
      attributes = settlement["settlementAttributes"]
      attributes if attributes.is_a?(Hash) && attributes["@type"] == "ion:IONPayment"
    end.compact
    if payments.length != 1
      errors << "#{relative.call(response_path)}: OFD cancellation outcome must carry one IONPayment"
      next
    end
    payment = payments.first
    amount = payment["amount"]
    refund = payment.dig("refund", "refundAmount")
    unless amount.is_a?(Numeric) && refund.is_a?(Numeric) && (refund - (amount - expected_fee)).abs <= 0.005
      errors << "#{relative.call(response_path)}: refund.refundAmount must equal payment amount minus cancellation fee"
    end
    if payment["status"] != "REFUNDED"
      errors << "#{relative.call(response_path)}: captured OFD payment must be REFUNDED after full cancellation"
    end
    allocated = Array(payment["settlementAccounts"]).select { |entry| %w[BAP BPP].include?(entry["allocationFor"]) }
    unless allocated.length >= 2 && allocated.all? { |entry| entry["allocatedAmount"] == 0 }
      errors << "#{relative.call(response_path)}: free full OFD cancellation must leave BAP and BPP allocations at zero"
    end
    outcome = [amount, refund, cancellation_fees, allocated.map { |entry| [entry["allocationFor"], entry["allocatedAmount"]] }.sort]
    planned_outcomes[request.dig("context", "try") == true ? :preview : :commit] = outcome if state == "PLANNED"
  end

  %w[PLANNED PREPARING READY].each do |state|
    errors << "OFD cancellation fixtures do not cover #{state}" unless observed_states.include?(state)
  end
  if planned_outcomes.keys.sort == %i[commit preview] && planned_outcomes[:preview] != planned_outcomes[:commit]
    errors << "OFD PLANNED cancellation preview and commit use different fee/refund arithmetic"
  elsif planned_outcomes.keys.sort != %i[commit preview]
    errors << "OFD cancellation fixtures must include both PLANNED preview and commit outcomes"
  end
end

if ofd_examples_root.directory?
  handover_state_channels = {
    "DELIVERY_ATTEMPT_FAILED" => "DELIVERY",
    "DELIVERY_FAILED" => "DELIVERY",
    "PICKUP_ATTEMPT_FAILED" => "SELF_PICKUP",
    "PICKUP_FAILED" => "SELF_PICKUP"
  }
  temporary_handover_states = %w[DELIVERY_ATTEMPT_FAILED PICKUP_ATTEMPT_FAILED]
  final_handover_states = %w[DELIVERY_FAILED PICKUP_FAILED]
  handover_documents = flow_documents.select do |path, document|
    next false unless path.start_with?(ofd_examples_root.to_s) && document.is_a?(Hash)
    Array(document.dig("message", "contract", "performance")).any? do |performance|
      handover_state_channels.key?(performance.dig("status", "code"))
    end
  end
  pattern_requires_handover = flow_documents.any? do |path, document|
    path == flow_root.join("flows/trade/patterns/online-food-delivery/v1/pattern.yaml").to_s &&
      document.to_s.include?("handoverAttempts")
  end

  if pattern_requires_handover || !handover_documents.empty?
    observed_handover_states = []
    handover_documents.each do |path, document|
      contract = document.dig("message", "contract") || {}
      Array(contract["performance"]).each do |performance|
        state = performance.dig("status", "code")
        next unless handover_state_channels.key?(state)

        observed_handover_states << state
        attributes = performance["performanceAttributes"] || {}
        attempts = Array(attributes["handoverAttempts"])
        if attempts.empty?
          errors << "#{relative.call(path)}: #{state} must carry handoverAttempts"
          next
        end
        if attributes.key?("deliveryOtp") || attributes.key?("pickupCode")
          errors << "#{relative.call(path)}: handover failure snapshots must not expose a usable OTP or pickup code"
        end
        ids = attempts.map { |attempt| attempt["id"] }
        numbers = attempts.map { |attempt| attempt["attemptNumber"] }
        if ids.any?(&:nil?) || ids.uniq.length != ids.length
          errors << "#{relative.call(path)}: handover attempt ids must be present and unique"
        end
        unless numbers == (1..attempts.length).to_a
          errors << "#{relative.call(path)}: handover attempt numbers must be contiguous from 1"
        end
        latest = attempts.last
        expected_channel = handover_state_channels.fetch(state)
        if latest["channel"] != expected_channel
          errors << "#{relative.call(path)}: #{state} latest handover channel must be #{expected_channel}"
        end
        if temporary_handover_states.include?(state)
          unless %w[REATTEMPT RESCHEDULE].include?(latest["nextAction"]) && latest["reattemptAt"]
            errors << "#{relative.call(path)}: #{state} must identify REATTEMPT or RESCHEDULE and reattemptAt"
          end
          next
        end

        effect = latest["financialEffect"]
        unless final_handover_states.include?(state) && effect.is_a?(Hash) && effect["type"] != "NONE"
          errors << "#{relative.call(path)}: #{state} must link a non-NONE financial or fulfilment effect"
          next
        end
        next unless effect["type"] == "REFUND"

        settlement = Array(contract["settlements"]).find { |entry| entry["id"] == effect["settlementId"] }
        refund_event = Array(settlement&.dig("settlementAttributes", "refundEvents")).find do |entry|
          entry["id"] == effect["refundEventId"]
        end
        unless refund_event
          errors << "#{relative.call(path)}: REFUND financialEffect must resolve settlementId and refundEventId"
          next
        end
        if effect["status"] != refund_event["status"]
          errors << "#{relative.call(path)}: handover financialEffect status must match the linked refund event"
        end
      end
    end
    handover_state_channels.each_key do |state|
      errors << "OFD handover fixtures do not cover #{state}" unless observed_handover_states.include?(state)
    end
  end
end

trade_errors_path = error_root.join("errors/trade.yaml")
trade_errors = load_document.call(trade_errors_path.to_s)
trade_errors = [] unless trade_errors.is_a?(Array)
trade_errors.each do |entry|
  %w[schema_ref flow_ref].each do |key|
    reference = entry[key]
    next unless reference.is_a?(String)
    target = if reference.start_with?(policy_public_base_url)
               repository_root.join(reference.delete_prefix("https://schema.ion.id/").split("#", 2).first)
             elsif reference.start_with?(flow_public_base_url)
               repository_root.join(reference.delete_prefix("https://schema.ion.id/").split("#", 2).first)
             elsif reference.start_with?(public_base_url)
               release_root.join(reference.delete_prefix(public_base_url).split("#", 2).first)
             elsif reference.match?(%r{\Ahttps?://})
               nil
             else
               release_root.join(reference.split("#", 2).first)
             end
    if target.nil?
      errors << "#{entry['code']}: #{key} uses an unsupported external target: #{reference}"
      next
    end
    errors << "#{entry['code']}: #{key} target does not exist: #{reference}" unless target.exist?
  end
end
error_registry = load_document.call(error_root.join("errors/registry.json").to_s) || {}
registered_trade_errors = Array(error_registry["errors"]).select { |entry| entry["sector"] == "trade" }
errors << "errors/registry.json does not match errors/trade.yaml" unless registered_trade_errors == trade_errors

if errors.empty?
  puts "Trade connection validation passed: #{flow_files.length} structured flow files, " \
       "#{active_policy_refs.length} concrete policy references, #{source_iris.uniq.length} policies, " \
       "#{trade_errors.length} Trade errors"
else
  warn "Trade connection validation failed with #{errors.length} error(s):"
  errors.each { |error| warn "- #{error}" }
  exit 1
end
