package ion.release2.trade.offer_mechanics

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}

trade_offer_attributes(offer) := attributes if {
	attributes := object.get(offer, "offerAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeOffer"
}

bundle_component_ids(attributes) := [component.resourceId |
	some component in object.get(object.get(object.get(attributes, "mechanics", {}), "bundle", {}), "components", [])
]

legacy_mechanics_fields := {"minBasketAmount", "maxDiscountAmount", "voucherCode"}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some offer_index
	offer := object.get(catalog, "offers", [])[offer_index]
	attributes := trade_offer_attributes(offer)
	object.get(attributes, "offerType", "") == "BUNDLE"
	component_ids := bundle_component_ids(attributes)
	covered_ids := object.get(offer, "resourceIds", [])
	{component_id | some component_id in component_ids} != {covered_id | some covered_id in covered_ids}
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0008] message.catalogs[%d].offers[%d]: BUNDLE resourceIds must exactly match mechanics.bundle.components resourceId values", [catalog_index, offer_index]),
	}
}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some offer_index
	offer := object.get(catalog, "offers", [])[offer_index]
	attributes := trade_offer_attributes(offer)
	object.get(attributes, "offerType", "") == "BUNDLE"
	component_ids := bundle_component_ids(attributes)
	count(component_ids) != count({component_id | some component_id in component_ids})
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0008] message.catalogs[%d].offers[%d].offerAttributes.mechanics.bundle.components: resourceId values must be unique", [catalog_index, offer_index]),
	}
}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some offer_index
	offer := object.get(catalog, "offers", [])[offer_index]
	attributes := trade_offer_attributes(offer)
	object.get(attributes, "mechanics", null) != null
	some field in legacy_mechanics_fields
	object.get(attributes, field, null) != null
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0008] message.catalogs[%d].offers[%d].offerAttributes.%s: legacy promotion field cannot be combined with grouped mechanics", [catalog_index, offer_index, field]),
	}
}

# METADATA
# title: Trade Offer grouped promotion mechanics are internally consistent
# description: Requires BUNDLE resourceIds to match unique mechanics component IDs and prevents legacy flat promotion fields from being combined with grouped mechanics.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0008
#   sector: trade
#   actions:
#     - catalog/publish
#     - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#     - schema/extension/trade/TradeOffer/v1/attributes.yaml
#   flow_paths:
#     - flows/trade/patterns/storefront/v1/pattern.yaml
#     - flows/trade/patterns/made-to-order/v1/pattern.yaml
#     - flows/trade/patterns/live-commerce/v1/pattern.yaml
#     - flows/trade/patterns/digital-goods/v1/pattern.yaml
#     - flows/trade/patterns/business-procurement/v1/pattern.yaml
#     - flows/trade/patterns/marketplace-inhouse/v1/pattern.yaml
#     - flows/trade/patterns/marketplace-listed/v1/pattern.yaml
#   error_paths:
#     - errors/trade.yaml
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	some violation in findings
}
