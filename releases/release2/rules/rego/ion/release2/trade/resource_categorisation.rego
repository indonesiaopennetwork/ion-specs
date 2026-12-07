package ion.release2.trade.resource_categorisation

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}

approved_taxonomy(taxonomy_ref) if {
	entry := data.ion.release2.taxonomy_registry[taxonomy_ref]
	object.get(entry, "status", "") == "approved"
}

# METADATA
# title: Trade external categorisation uses registered taxonomies
# description: Requires every taxonomyRef in an optional Trade Resource categorisation array to identify an approved external taxonomy version in the Release 2 taxonomy registry.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0005
#   sector: trade
#   actions:
#     - catalog/publish
#     - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#     - schema/extension/trade/TradeResource/v1/attributes.yaml
#     - schema/registries/taxonomies.yaml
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
#   data_paths:
#     - data.ion.release2.taxonomy_registry
violations contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	some categorisation_index
	entry := object.get(attributes, "categorisation", [])[categorisation_index]
	taxonomy_ref := object.get(entry, "taxonomyRef", "")
	not approved_taxonomy(taxonomy_ref)
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0005] message.catalogs[%d].resources[%d].resourceAttributes.categorisation[%d].taxonomyRef: %q is not an approved Release 2 taxonomy", [catalog_index, resource_index, categorisation_index, taxonomy_ref]),
	}
}
