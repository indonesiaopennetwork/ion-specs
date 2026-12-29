package ion.release2.trade.resource_tags

import rego.v1

tag_registry := {
	"ion://policy/tag.best-seller": {"status": "draft", "maxValidityDays": 30, "comparisonScope": "SAME_CRC"},
	"ion://policy/tag.sellers-pick": {"status": "draft", "maxValidityDays": 90},
}

catalog_with_tags(tags) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": [{
		"id": "RESOURCE-001",
		"resourceAttributes": {
			"@type": "ion:IONTradeResource",
			"crc": "TRC-electronics",
			"discoveryHints": {"tags": tags},
		},
	}]}]},
}

catalog_without_crc(tags) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": [{
		"id": "RESOURCE-001",
		"resourceAttributes": {
			"@type": "ion:IONTradeResource",
			"discoveryHints": {"tags": tags},
		},
	}]}]},
}

tag(tag_ref, valid_from, valid_until) := {
	"tagRef": tag_ref,
	"validFrom": valid_from,
	"validUntil": valid_until,
}

test_ION_R2_TRD_0007_accepts_maximum_inclusive_period if {
	input_value := catalog_with_tags([tag("ion://policy/tag.best-seller", "2026-12-01T00:00:00+07:00", "2026-12-30T23:59:59+07:00")])
	result := violations with input as input_value with data.ion.release2.tag_registry as tag_registry
	count(result) == 0
}

test_ION_R2_TRD_0007_rejects_unregistered_tag if {
	input_value := catalog_with_tags([tag("ion://policy/tag.unknown", "2026-12-01T00:00:00Z", "2026-12-02T00:00:00Z")])
	result := violations with input as input_value with data.ion.release2.tag_registry as tag_registry
	count(result) == 1
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0007]")
	contains(violation.message, "not a registered active TAG policy")
}

test_ION_R2_TRD_0007_rejects_reversed_period if {
	input_value := catalog_with_tags([tag("ion://policy/tag.best-seller", "2026-12-02T00:00:00Z", "2026-12-01T00:00:00Z")])
	result := violations with input as input_value with data.ion.release2.tag_registry as tag_registry
	count(result) >= 1
	some violation in result
	contains(violation.message, "validUntil must be after validFrom")
}

test_ION_R2_TRD_0007_rejects_period_over_policy_limit if {
	input_value := catalog_with_tags([tag("ion://policy/tag.best-seller", "2026-12-01T00:00:00Z", "2026-12-31T00:00:00Z")])
	result := violations with input as input_value with data.ion.release2.tag_registry as tag_registry
	count(result) == 1
	some violation in result
	contains(violation.message, "exceeds 30 days")
}

test_ION_R2_TRD_0007_rejects_duplicate_tag_refs if {
	tags := [
		tag("ion://policy/tag.best-seller", "2026-12-01T00:00:00Z", "2026-12-02T00:00:00Z"),
		tag("ion://policy/tag.best-seller", "2026-12-03T00:00:00Z", "2026-12-04T00:00:00Z"),
	]
	result := violations with input as catalog_with_tags(tags) with data.ion.release2.tag_registry as tag_registry
	count(result) == 1
	some violation in result
	contains(violation.message, "tagRef values must be unique")
}

test_ION_R2_TRD_0007_requires_crc_for_same_crc_tag if {
	tags := [tag("ion://policy/tag.best-seller", "2026-12-01T00:00:00Z", "2026-12-02T00:00:00Z")]
	result := violations with input as catalog_without_crc(tags) with data.ion.release2.tag_registry as tag_registry
	count(result) == 1
	some violation in result
	contains(violation.message, "with SAME_CRC comparison scope")
}

test_ION_R2_TRD_0007_ignores_absent_tags if {
	result := violations with input as catalog_with_tags([]) with data.ion.release2.tag_registry as tag_registry
	count(result) == 0
}
