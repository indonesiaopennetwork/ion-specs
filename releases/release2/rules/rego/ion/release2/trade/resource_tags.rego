package ion.release2.trade.resource_tags

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}
nanoseconds_per_day := 86400000000000

registered_tag(tag_ref) := entry if {
	entry := data.ion.release2.tag_registry[tag_ref]
	object.get(entry, "status", "") in {"draft", "ratified"}
}

local_date_midnight_ns(timestamp) := time.parse_rfc3339_ns(sprintf("%sT00:00:00Z", [substring(timestamp, 0, 10)]))

inclusive_calendar_days(valid_from, valid_until) := ((local_date_midnight_ns(valid_until) - local_date_midnight_ns(valid_from)) / nanoseconds_per_day) + 1

tag_refs(tags) := [tag.tagRef |
	some tag in tags
]

findings contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some resource_index
	resource := object.get(catalog, "resources", [])[resource_index]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeResource"
	some tag_index
	tag := object.get(object.get(attributes, "discoveryHints", {}), "tags", [])[tag_index]
	not registered_tag(tag.tagRef)
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0007] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.tags[%d].tagRef: %q is not a registered active TAG policy", [catalog_index, resource_index, tag_index, tag.tagRef]),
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
	some tag_index
	tag := object.get(object.get(attributes, "discoveryHints", {}), "tags", [])[tag_index]
	time.parse_rfc3339_ns(tag.validUntil) <= time.parse_rfc3339_ns(tag.validFrom)
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0007] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.tags[%d]: validUntil must be after validFrom", [catalog_index, resource_index, tag_index]),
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
	some tag_index
	tag := object.get(object.get(attributes, "discoveryHints", {}), "tags", [])[tag_index]
	entry := registered_tag(tag.tagRef)
	inclusive_calendar_days(tag.validFrom, tag.validUntil) > entry.maxValidityDays
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0007] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.tags[%d]: inclusive validity exceeds %d days for %q", [catalog_index, resource_index, tag_index, entry.maxValidityDays, tag.tagRef]),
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
	tags := object.get(object.get(attributes, "discoveryHints", {}), "tags", [])
	refs := tag_refs(tags)
	count(refs) != count({ref | some ref in refs})
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0007] message.catalogs[%d].resources[%d].resourceAttributes.discoveryHints.tags: tagRef values must be unique", [catalog_index, resource_index]),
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
	object.get(attributes, "crc", "") == ""
	some tag_index
	tag := object.get(object.get(attributes, "discoveryHints", {}), "tags", [])[tag_index]
	entry := registered_tag(tag.tagRef)
	object.get(entry, "comparisonScope", "") == "SAME_CRC"
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0007] message.catalogs[%d].resources[%d].resourceAttributes.crc: required by discoveryHints.tags[%d] policy %q with SAME_CRC comparison scope", [catalog_index, resource_index, tag_index, tag.tagRef]),
	}
}

# METADATA
# title: Trade Resource discovery tags use registered policies and valid periods
# description: Requires unique registered TAG policy references, ordered validity timestamps, inclusive calendar periods no longer than each policy's maxValidityDays, and crc when a tag compares within SAME_CRC.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0007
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
#   policy_iris:
#     - ion://policy/tag.back-in-stock
#     - ion://policy/tag.best-seller
#     - ion://policy/tag.exclusive
#     - ion://policy/tag.limited-edition
#     - ion://policy/tag.new-arrival
#     - ion://policy/tag.sellers-pick
#     - ion://policy/tag.trending
#   config_keys: []
#   data_paths:
#     - data.ion.release2.tag_registry
violations contains violation if {
	some violation in findings
}
