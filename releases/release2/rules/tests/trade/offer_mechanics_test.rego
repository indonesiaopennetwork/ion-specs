package ion.release2.trade.offer_mechanics

import rego.v1

bundle_catalog(resource_ids, components) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"offers": [{
		"id": "OFFER-BUNDLE-001",
		"resourceIds": resource_ids,
		"offerAttributes": {
			"@type": "ion:IONTradeOffer",
			"offerType": "BUNDLE",
			"mechanics": {"bundle": {"components": components}},
		},
	}]}]},
}

components := [
	{"resourceId": "RESOURCE-A", "quantity": 1},
	{"resourceId": "RESOURCE-B", "quantity": 2},
]

test_ION_R2_TRD_0008_accepts_matching_bundle_coverage if {
	result := violations with input as bundle_catalog(["RESOURCE-A", "RESOURCE-B"], components)
	count(result) == 0
}

test_ION_R2_TRD_0008_rejects_bundle_coverage_mismatch if {
	result := violations with input as bundle_catalog(["RESOURCE-A", "RESOURCE-C"], components)
	count(result) == 1
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0008]")
	contains(violation.message, "must exactly match")
}

test_ION_R2_TRD_0008_rejects_duplicate_bundle_component if {
	duplicate := [
		{"resourceId": "RESOURCE-A", "quantity": 1},
		{"resourceId": "RESOURCE-A", "quantity": 2},
	]
	result := violations with input as bundle_catalog(["RESOURCE-A"], duplicate)
	count(result) == 1
	some violation in result
	contains(violation.message, "resourceId values must be unique")
}

test_ION_R2_TRD_0008_rejects_legacy_flat_field_with_mechanics if {
	input_value := bundle_catalog(["RESOURCE-A", "RESOURCE-B"], components)
	attributes := object.union(input_value.message.catalogs[0].offers[0].offerAttributes, {"maxDiscountAmount": 10000})
	offer := object.union(input_value.message.catalogs[0].offers[0], {"offerAttributes": attributes})
	changed := object.union(input_value, {"message": {"catalogs": [{"offers": [offer]}]}})
	result := violations with input as changed
	count(result) == 1
	some violation in result
	contains(violation.message, "legacy promotion field")
}

test_ION_R2_TRD_0008_ignores_non_bundle_offer if {
	input_value := {
		"context": {"action": "catalog/publish"},
		"message": {"catalogs": [{"offers": [{"offerAttributes": {"@type": "ion:IONTradeOffer", "offerType": "DISCOUNT", "mechanics": {"discount": {}}}}]}]},
	}
	result := violations with input as input_value
	count(result) == 0
}
