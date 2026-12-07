package ion.release2.trade.resource_variants

import rego.v1

variant_groups := [
	{"id": "color", "name": {"id": "Warna", "en": "Color"}},
	{"id": "storage", "name": {"id": "Penyimpanan", "en": "Storage"}},
	{"id": "ram", "name": {"id": "Memori", "en": "Memory"}},
]

variant_resource(id, color_code, color_id, color_en, storage, ram, is_default) := {
	"id": id,
	"resourceAttributes": {
		"@type": "ion:IONTradeResource",
		"resourceStructure": "VARIANT",
		"resourceTangibility": "PHYSICAL",
		"variantFamilyId": "PHONE-FAMILY",
		"isDefaultVariant": is_default,
		"variantGroups": variant_groups,
		"variantValues": [
			{"option": "color", "code": color_code, "value": {"id": color_id, "en": color_en}},
			{"option": "storage", "code": sprintf("%vgb", [storage]), "value": {"id": sprintf("%v GB", [storage]), "en": sprintf("%v GB", [storage])}},
			{"option": "ram", "code": sprintf("%vgb", [ram]), "value": {"id": sprintf("%v GB", [ram]), "en": sprintf("%v GB", [ram])}},
		],
		"physical": {"appearance": {"color": color_en}},
		"electronics": {
			"storage": {"unitQuantity": storage, "unitText": "GB"},
			"ram": {"unitQuantity": ram, "unitText": "GB"},
		},
	},
}

variant_catalog(resources) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": resources}]},
}

valid_resources := [
	variant_resource("PHONE-BLACK-256", "phantom-black", "Hitam Phantom", "Phantom Black", 256, 8, true),
	variant_resource("PHONE-BLUE-512", "navy-blue", "Biru Navy", "Navy Blue", 512, 12, false),
]

test_ION_R2_TRD_0003_accepts_consistent_family if {
	result := violations with input as variant_catalog(valid_resources)
	count(result) == 0
}

test_ION_R2_TRD_0003_rejects_missing_default if {
	resources := [
		variant_resource("PHONE-BLACK-256", "phantom-black", "Hitam Phantom", "Phantom Black", 256, 8, false),
		variant_resource("PHONE-BLUE-512", "navy-blue", "Biru Navy", "Navy Blue", 512, 12, false),
	]
	result := violations with input as variant_catalog(resources)
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0003]")
	contains(violation.message, "must declare exactly one default SKU")
}

test_ION_R2_TRD_0003_rejects_duplicate_group_ids if {
	groups := array.concat(array.slice(variant_groups, 0, 2), [variant_groups[1]])
	changed := object.union(valid_resources[0], {"resourceAttributes": object.union(valid_resources[0].resourceAttributes, {"variantGroups": groups})})
	result := violations with input as variant_catalog([changed])
	some violation in result
	contains(violation.message, "group ids must be unique")
}

test_ION_R2_TRD_0003_rejects_selection_axis_mismatch if {
	values := [valid_resources[0].resourceAttributes.variantValues[1], valid_resources[0].resourceAttributes.variantValues[0], valid_resources[0].resourceAttributes.variantValues[2]]
	changed := object.union(valid_resources[0], {"resourceAttributes": object.union(valid_resources[0].resourceAttributes, {"variantValues": values})})
	result := violations with input as variant_catalog([changed])
	some violation in result
	contains(violation.message, "must match variantGroups ids exactly once and in group order")
}

test_ION_R2_TRD_0003_rejects_group_mismatch if {
	third := object.union(variant_groups[2], {"name": {"id": "RAM", "en": "RAM"}})
	changed_groups := array.concat(array.slice(variant_groups, 0, 2), [third])
	changed := object.union(valid_resources[1], {"resourceAttributes": object.union(valid_resources[1].resourceAttributes, {"variantGroups": changed_groups})})
	result := violations with input as variant_catalog([valid_resources[0], changed])
	some violation in result
	contains(violation.message, "must use identical ordered variantGroups")
}

test_ION_R2_TRD_0003_rejects_duplicate_combination_by_code if {
	duplicate := variant_resource("PHONE-BLACK-256-SECOND", "PHANTOM-BLACK", "Hitam Legam", "Jet Black", 256, 8, false)
	result := violations with input as variant_catalog([valid_resources[0], duplicate])
	some violation in result
	contains(violation.message, "duplicate option-code combination")
}

test_ION_R2_TRD_0003_rejects_axis_value_mismatch if {
	first := object.union(valid_resources[0].resourceAttributes.variantValues[0], {"value": {"id": "Biru", "en": "Blue"}})
	values := array.concat([first], array.slice(valid_resources[0].resourceAttributes.variantValues, 1, 3))
	changed := object.union(valid_resources[0], {"resourceAttributes": object.union(valid_resources[0].resourceAttributes, {"variantValues": values})})
	result := violations with input as variant_catalog([changed])
	some violation in result
	contains(violation.message, "must agree with the canonical color attribute")
}

test_ION_R2_TRD_0003_ignores_unrelated_action if {
	input_value := object.union(variant_catalog(valid_resources), {"context": {"action": "confirm"}})
	result := violations with input as input_value
	count(result) == 0
}

test_ION_R2_TRD_0003_ignores_non_trade_resources if {
	resource := {"id": "OTHER", "resourceAttributes": {"@type": "example:OtherResource", "resourceStructure": "VARIANT"}}
	result := violations with input as variant_catalog([resource])
	count(result) == 0
}
