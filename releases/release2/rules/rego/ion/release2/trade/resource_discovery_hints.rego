package ion.release2.trade.resource_discovery_hints

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}

filter_value_matches(attributes, hint_filter) if {
	path := hint_filter.path
	some value in hint_filter.values
	json.patch(attributes, [{"op": "test", "path": path, "value": value}])
}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	some filter_index
	hint_filter := object.get(object.get(attributes, "discoveryHints", {}), "filters", [])[filter_index]
	object.get(hint_filter, "path", "") != ""
	not filter_value_matches(attributes, hint_filter)
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0006] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.filters[%d]: values must include the scalar at path %q", [catalog_index, resource_index, filter_index, hint_filter.path]),
	}
}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	some related_index
	related := object.get(object.get(attributes, "discoveryHints", {}), "relatedProducts", [])[related_index]
	object.get(related, "resourceId", "") != ""
	related.resourceId == object.get(resource, "id", "")
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0006] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.relatedProducts[%d].resourceId: a Resource cannot relate to itself", [catalog_index, resource_index, related_index]),
	}
}

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	object.get(attributes, "variantFamilyId", "") != ""
	some related_index
	related := object.get(object.get(attributes, "discoveryHints", {}), "relatedProducts", [])[related_index]
	object.get(related, "variantFamilyId", "") == attributes.variantFamilyId
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0006] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.relatedProducts[%d].variantFamilyId: a Resource cannot relate to its own variant family", [catalog_index, resource_index, related_index]),
	}
}

# METADATA
# title: Trade Resource discovery hints are internally consistent
# description: Rejects filter paths whose scalar value is not declared by the current SKU and related-product hints that refer to the current Resource or its own variant family.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0006
#   sector: trade
#   actions:
#     - catalog/publish
#     - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#     - schema/extension/trade/TradeResource/v1/attributes.yaml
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
