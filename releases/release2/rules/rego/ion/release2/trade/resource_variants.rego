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
	family_id := object.get(attributes, "variantFamilyId", "")
	family_id != ""
}

family_resources(catalog, family_id) := [resource |
	some resource in trade_variant_resources(catalog)
	resource.resourceAttributes.variantFamilyId == family_id
]

group_ids(resource) := [group.id |
	some group in object.get(resource.resourceAttributes, "variantGroups", [])
]

option_order(resource) := [entry.option |
	some entry in object.get(resource.resourceAttributes, "variantValues", [])
]

combination_key(resource) := concat("|", [sprintf("%s=%s", [lower(entry.option), lower(entry.code)]) |
	some entry in object.get(resource.resourceAttributes, "variantValues", [])
])

default_count(resources) := count([resource |
	some resource in resources
	object.get(resource.resourceAttributes, "isDefaultVariant", false) == true
])

group_mismatch(resources) if {
	count(resources) > 1
	baseline := resources[0].resourceAttributes.variantGroups
	some resource in array.slice(resources, 1, count(resources))
	resource.resourceAttributes.variantGroups != baseline
}

duplicate_group_ids(resource) if {
	ids := group_ids(resource)
	count({id | some id in ids}) != count(ids)
}

selection_axes_mismatch(resource) if {
	group_ids(resource) != option_order(resource)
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

canonical_axis_value(attributes, "ram") := value if {
	ram := attributes.electronics.ram
	value := sprintf("%v %v", [ram.unitQuantity, ram.unitText])
}

normalized(value) := lower(trim_space(sprintf("%v", [value])))

localized_value_matches(value, canonical) if {
	normalized(value.id) == normalized(canonical)
}

localized_value_matches(value, canonical) if {
	normalized(value.en) == normalized(canonical)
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
	duplicate_group_ids(resource)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources[%d].resourceAttributes.variantGroups: group ids must be unique", [catalog_index, resource_index]),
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
	selection_axes_mismatch(resource)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources[%d].resourceAttributes.variantValues: options must match variantGroups ids exactly once and in group order", [catalog_index, resource_index]),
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
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q must use identical ordered variantGroups", [catalog_index, family_id]),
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
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources: variant family %q contains a duplicate option-code combination", [catalog_index, family_id]),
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
	not localized_value_matches(entry.value, canonical)
	finding := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0003] message.catalogs[%d].resources[%d].resourceAttributes.variantValues[%d].value: a localized value must agree with the canonical %s attribute", [catalog_index, resource_index, value_index, entry.option]),
	}
}

# METADATA
# title: Trade variant families are internally consistent
# description: Requires each Trade SKU family to declare one default, identical ordered groups, one localized coded value per group, unique combinations, and values that agree with canonical product attributes.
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
