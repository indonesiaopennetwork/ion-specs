package ion.release2.trade.resource_variants

import rego.v1

variant_resource(id, color, storage, is_default) := {
	"id": id,
	"resourceAttributes": {
		"@type": "ion:IONTradeResource",
		"resourceStructure": "VARIANT",
		"resourceTangibility": "PHYSICAL",
		"parentResourceId": "PHONE-FAMILY",
		"isDefaultVariant": is_default,
		"variantGroup": {"id": "PHONE-VARIANTS", "name": {"id": "Warna", "en": "Color"}, "variantOn": "color"},
		"variantValues": [{"option": "color", "value": color}, {"option": "storage", "value": storage}],
		"physical": {"appearance": {"color": color}},
		"electronics": {"storage": {"unitQuantity": to_number(trim_suffix(storage, " GB")), "unitText": "GB"}},
	},
}

variant_catalog(resources) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": resources}]},
}

valid_resources := [
	variant_resource("PHONE-BLACK-256", "Phantom Black", "256 GB", true),
	variant_resource("PHONE-BLUE-128", "Navy Blue", "128 GB", false),
]

test_ION_R2_TRD_0003_accepts_consistent_family if {
	result := violations with input as variant_catalog(valid_resources)
	count(result) == 0
}

test_ION_R2_TRD_0003_rejects_missing_default if {
	resources := [
		variant_resource("PHONE-BLACK-256", "Phantom Black", "256 GB", false),
		variant_resource("PHONE-BLUE-128", "Navy Blue", "128 GB", false),
	]
	result := violations with input as variant_catalog(resources)
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0003]")
	contains(violation.message, "must declare exactly one default SKU")
}

test_ION_R2_TRD_0003_rejects_primary_axis_mismatch if {
	resource := object.union(valid_resources[0], {"resourceAttributes": object.union(valid_resources[0].resourceAttributes, {"variantValues": [{"option": "storage", "value": "256 GB"}, {"option": "color", "value": "Phantom Black"}]})})
	result := violations with input as variant_catalog([resource])
	some violation in result
	contains(violation.message, "must equal variantGroup.variantOn")
}

test_ION_R2_TRD_0003_rejects_group_mismatch if {
	changed := object.union(valid_resources[1], {"resourceAttributes": object.union(valid_resources[1].resourceAttributes, {"variantGroup": {"id": "OTHER", "name": {"id": "Warna", "en": "Color"}, "variantOn": "color"}})})
	result := violations with input as variant_catalog([valid_resources[0], changed])
	some violation in result
	contains(violation.message, "must use one identical variantGroup")
}

test_ION_R2_TRD_0003_rejects_option_order_mismatch if {
	changed := object.union(valid_resources[1], {"resourceAttributes": object.union(valid_resources[1].resourceAttributes, {"variantValues": [{"option": "storage", "value": "128 GB"}, {"option": "color", "value": "Navy Blue"}]})})
	result := violations with input as variant_catalog([valid_resources[0], changed])
	some violation in result
	contains(violation.message, "must use the same options in the same order")
}

test_ION_R2_TRD_0003_rejects_duplicate_combination_case_insensitively if {
	duplicate := variant_resource("PHONE-BLACK-256-SECOND", "phantom black", "256 GB", false)
	result := violations with input as variant_catalog([valid_resources[0], duplicate])
	some violation in result
	contains(violation.message, "duplicate option-value combination")
}

test_ION_R2_TRD_0003_rejects_axis_value_mismatch if {
	changed := object.union(valid_resources[0], {"resourceAttributes": object.union(valid_resources[0].resourceAttributes, {"variantValues": [{"option": "color", "value": "Navy Blue"}, {"option": "storage", "value": "256 GB"}]})})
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
