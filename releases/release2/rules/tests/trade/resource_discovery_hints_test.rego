package ion.release2.trade.resource_discovery_hints

import rego.v1

catalog_with_hints(discovery_hints) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": [{
		"id": "RESOURCE-001",
		"resourceAttributes": {
			"@type": "ion:IONTradeResource",
			"variantFamilyId": "FAMILY-001",
			"identity": {"brand": "Aurora"},
			"discoveryHints": discovery_hints,
		},
	}]}]},
}

test_ION_R2_TRD_0006_accepts_consistent_hints if {
	hints := {
		"filters": [{"code": "brand", "label": {"id": "Merek"}, "values": ["Aurora"], "path": "/identity/brand"}],
		"relatedProducts": [{"relation": "SIMILAR", "resourceId": "RESOURCE-002"}],
	}
	result := violations with input as catalog_with_hints(hints)
	count(result) == 0
}

test_ION_R2_TRD_0006_rejects_filter_value_mismatch if {
	hints := {"filters": [{"code": "brand", "label": {"id": "Merek"}, "values": ["Other"], "path": "/identity/brand"}]}
	result := violations with input as catalog_with_hints(hints)
	count(result) == 1
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0006]")
}

test_ION_R2_TRD_0006_rejects_resource_self_reference if {
	hints := {"relatedProducts": [{"relation": "SIMILAR", "resourceId": "RESOURCE-001"}]}
	result := violations with input as catalog_with_hints(hints)
	count(result) == 1
	some violation in result
	contains(violation.message, ".resourceId: a Resource cannot relate to itself")
}

test_ION_R2_TRD_0006_rejects_family_self_reference if {
	hints := {"relatedProducts": [{"relation": "SIMILAR", "variantFamilyId": "FAMILY-001"}]}
	result := violations with input as catalog_with_hints(hints)
	count(result) == 1
	some violation in result
	contains(violation.message, ".variantFamilyId: a Resource cannot relate to its own variant family")
}

test_ION_R2_TRD_0006_ignores_absent_hints if {
	result := violations with input as catalog_with_hints({})
	count(result) == 0
}
