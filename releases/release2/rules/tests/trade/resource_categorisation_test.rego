package ion.release2.trade.resource_categorisation

import rego.v1

approved_registry := {"ion://policy/taxonomy/shopify-product-2026-08": {"status": "approved"}}

catalog_with_taxonomy(taxonomy_ref) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"resources": [{
		"id": "RESOURCE-001",
		"resourceAttributes": {
			"@type": "ion:IONTradeResource",
			"categorisation": [{
				"taxonomyRef": taxonomy_ref,
				"code": "aa-1-2",
				"path": "Apparel & Accessories > Shoes",
				"primary": true,
			}],
		},
	}]}]},
}

test_ION_R2_TRD_0005_accepts_registered_taxonomy if {
	result := violations with input as catalog_with_taxonomy("ion://policy/taxonomy/shopify-product-2026-08") with data.ion.release2.taxonomy_registry as approved_registry
	count(result) == 0
}

test_ION_R2_TRD_0005_rejects_unregistered_taxonomy if {
	result := violations with input as catalog_with_taxonomy("ion://policy/taxonomy/example-1") with data.ion.release2.taxonomy_registry as approved_registry
	count(result) == 1
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0005]")
}

test_ION_R2_TRD_0005_ignores_absent_categorisation if {
	input_value := {
		"context": {"action": "catalog/publish"},
		"message": {"catalogs": [{"resources": [{"resourceAttributes": {"@type": "ion:IONTradeResource"}}]}]},
	}
	result := violations with input as input_value with data.ion.release2.taxonomy_registry as approved_registry
	count(result) == 0
}
