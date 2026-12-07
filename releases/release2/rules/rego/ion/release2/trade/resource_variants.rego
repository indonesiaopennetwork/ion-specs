package ion.release2.trade.resource_variants

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}

trade_variant_resources(catalog) := [resource |
	some resource in object.get(catalog, "resources", [])
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	object.get(attributes, "resourceStructure", "") == "VARIANT"
]

family_ids(catalog) := {family_id |
	some resource in trade_variant_resources(catalog)
	attributes := resource.resourceAttributes
	family_id := object.get(attributes, "parentResourceId", "")
	family_id != ""
}

family_resources(catalog, family_id) := [resource |
	some resource in trade_variant_resources(catalog)
	resource.resourceAttributes.parentResourceId == family_id
]

option_order(resource) := [entry.option |
	some entry in object.get(resource.resourceAttributes, "variantValues", [])
]

combination_key(resource) := concat("|", [sprintf("%s=%s", [lower(entry.option), lower(trim_space(entry.value))]) |
	some entry in object.get(resource.resourceAttributes, "variantValues", [])
])

default_count(resources) := count([resource |
	some resource in resources
	object.get(resource.resourceAttributes, "isDefaultVariant", false) == true
])

group_mismatch(resources) if {
	count(resources) > 1
	baseline := resources[0].resourceAttributes.variantGroup
	some resource in array.slice(resources, 1, count(resources))
	resource.resourceAttributes.variantGroup != baseline
}

option_order_mismatch(resources) if {
	count(resources) > 1
	baseline := option_order(resources[0])
	some resource in array.slice(resources, 1, count(resources))
	option_order(resource) != baseline
}

duplicate_combination(resources) if {
	keys := {combination_key(resource) | some resource in resources}
	count(keys) != count(resources)
}

canonical_axis_value(attributes, "color") := value if {
	value := attributes.physical.appearance.color
}

canonical_axis_value(attributes, "colour") := value if {
	value := attributes.physical.appearance.color
}

canonical_axis_value(attributes, "size") := value if {
	value := attributes.fashion.size
}

canonical_axis_value(attributes, "storage") := value if {
	storage := attributes.electronics.storage
	value := sprintf("%v %v", [storage.unitQuantity, storage.unitText])
}

normalized(value) := lower(trim_space(sprintf("%v", [value])))

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := resource.resourceAttributes
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	object.get(attributes, "resourceStructure", "") == "VARIANT"
	first := attributes.variantValues[0]
	first.option != attributes.variantGroup.variantOn
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources[%d].resourceAttributes.variantValues[0].option: must equal variantGroup.variantOn", [catalog_index, resource_index]),
	}
}

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some family_id in family_ids(catalog)
	resources := family_resources(catalog, family_id)
	default_count(resources) != 1
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q must declare exactly one default SKU", [catalog_index, family_id]),
	}
}

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some family_id in family_ids(catalog)
	resources := family_resources(catalog, family_id)
	group_mismatch(resources)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q must use one identical variantGroup", [catalog_index, family_id]),
	}
}

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some family_id in family_ids(catalog)
	resources := family_resources(catalog, family_id)
	option_order_mismatch(resources)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q must use the same options in the same order", [catalog_index, family_id]),
	}
}

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some family_id in family_ids(catalog)
	resources := family_resources(catalog, family_id)
	duplicate_combination(resources)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q contains a duplicate option-value combination", [catalog_index, family_id]),
	}
}

findings contains finding if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := resource.resourceAttributes
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	object.get(attributes, "resourceStructure", "") == "VARIANT"
	some value_index
	entry := attributes.variantValues[value_index]
	canonical := canonical_axis_value(attributes, lower(entry.option))
	normalized(entry.value) != normalized(canonical)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources[%d].resourceAttributes.variantValues[%d].value: must agree with the canonical %s attribute", [catalog_index, resource_index, value_index, entry.option]),
	}
}

# METADATA
# title: Trade variant families are internally consistent
# description: Requires each Trade SKU family to declare one default, one shared group and option order, unique combinations, and values that agree with canonical product attributes.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0003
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
#     - flows/trade/patterns/digital-goods/v1/pattern.yaml
#   error_paths:
#     - errors/trade.yaml
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	some violation in findings
}
