package ion.release3.hospitality.ticketing

import rego.v1

contract_actions := {"select", "on_select", "init", "on_init", "confirm", "on_confirm", "status", "on_status", "update", "on_update", "cancel", "on_cancel"}

catalog_actions := {"catalog/publish", "on_discover"}

valid_catalog_resource(attributes) if {
	attributes.crc == "HSC-events"
}

event_resource(resource) if {
	resource.resourceAttributes["@type"] == "ion:IONHospitalityResource"
}

valid_catalog_offer(catalog, offer) if {
	some resource in catalog.resources
	event_resource(resource)
	resource.id in offer.resourceIds
}

valid_commitment_reference(commitment) if {
	commitment.offer.id != ""
	some entry in commitment.resources
	event_resource(entry.resource)
	entry.resource.id in commitment.offer.resourceIds
}

valid_seat_count(allocation) if {
	seats := object.get(allocation, "seatIds", [])
	count(seats) == allocation.admissions
	count({seat | some seat in seats}) == allocation.admissions
}

# METADATA
# title: Event catalogue resource classification
# description: Requires the Event Booking resource to use the HSC-events catalogue resource category.
# scope: rule
# custom:
#   ion_rule_id: ION-R3-HSP-0001
#   sector: hospitality
#   actions:
#   - catalog/publish
#   - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#   - schema/extension/hospitality/HospitalityResource/v1/attributes.yaml
#   flow_paths:
#   - flows/hospitality/patterns/event-booking/v1/pattern.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in catalog_actions
	some ci, ri
	resource := input.message.catalogs[ci].resources[ri]
	attributes := object.get(resource, "resourceAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONHospitalityResource"
	not valid_catalog_resource(attributes)
	violation := {"code": "POL_ELIGIBILITY_NOT_MET", "message": sprintf("[ION-R3-HSP-0001] message.catalogs[%d].resources[%d]: invalid event CRC", [ci, ri])}
}

# METADATA
# title: Event catalogue offer references
# description: Requires a core offer resourceIds entry to resolve to an event Resource in the same catalogue.
# scope: rule
# custom:
#   ion_rule_id: ION-R3-HSP-0002
#   sector: hospitality
#   actions:
#   - catalog/publish
#   - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#   - schema/extension/hospitality/HospitalityOffer/v1/attributes.yaml
#   flow_paths:
#   - flows/hospitality/patterns/event-booking/v1/pattern.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in catalog_actions
	some ci, oi
	catalog := input.message.catalogs[ci]
	offer := catalog.offers[oi]
	attributes := object.get(offer, "offerAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONHospitalityOffer"
	not valid_catalog_offer(catalog, offer)
	violation := {"code": "POL_ELIGIBILITY_NOT_MET", "message": sprintf("[ION-R3-HSP-0002] message.catalogs[%d].offers[%d]: unresolved event reference", [ci, oi])}
}

# METADATA
# title: Commitment offer and event reference integrity
# description: Requires the core Offer ID and an Offer resourceIds entry that resolves to an event Resource in the Commitment.
# scope: rule
# custom:
#   ion_rule_id: ION-R3-HSP-0003
#   sector: hospitality
#   actions:
#   - select
#   - on_select
#   - init
#   - on_init
#   - confirm
#   - on_confirm
#   - status
#   - on_status
#   - update
#   - on_update
#   - cancel
#   - on_cancel
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#   - schema/extension/hospitality/HospitalityCommitment/v1/attributes.yaml
#   flow_paths:
#   - flows/hospitality/patterns/event-booking/v1/pattern.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in contract_actions
	some ci
	commitment := input.message.contract.commitments[ci]
	attributes := object.get(commitment, "commitmentAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONHospitalityCommitment"
	not valid_commitment_reference(commitment)
	violation := {"code": "POL_ELIGIBILITY_NOT_MET", "message": sprintf("[ION-R3-HSP-0003] message.contract.commitments[%d]: inconsistent offer or event reference", [ci])}
}

# METADATA
# title: Assigned seats match admission quantity
# description: Rejects allocated seats whose count or unique count differs from admission quantity for an assigned allocation.
# scope: rule
# custom:
#   ion_rule_id: ION-R3-HSP-0004
#   sector: hospitality
#   actions:
#   - select
#   - on_select
#   - init
#   - on_init
#   - confirm
#   - on_confirm
#   - status
#   - on_status
#   - update
#   - on_update
#   - cancel
#   - on_cancel
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#   - schema/extension/hospitality/HospitalityCommitment/v1/attributes.yaml
#   flow_paths:
#   - flows/hospitality/variants/event-booking/exact-seat/v1/variant.yaml
#   - flows/hospitality/variants/event-booking/auto-assign-seats/v1/variant.yaml
#   - flows/hospitality/variants/event-booking/table-booking/v1/variant.yaml
#   - flows/hospitality/variants/event-booking/mixed-allocation/v1/variant.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in contract_actions
	some ci, ai
	attributes := input.message.contract.commitments[ci].commitmentAttributes
	object.get(attributes, "@type", "") == "ion:IONHospitalityCommitment"
	allocation := attributes.allocations[ai]
	allocation.mode in {"EXACT_SEAT", "AUTO_ASSIGN", "WHOLE_TABLE", "TABLE_SEAT"}
	allocation.allocationState in {"PROPOSED", "HELD", "COMMITTED"}
	not valid_seat_count(allocation)
	violation := {"code": "POL_ELIGIBILITY_NOT_MET", "message": sprintf("[ION-R3-HSP-0004] message.contract.commitments[%d].commitmentAttributes.allocations[%d]: assigned seat count or uniqueness mismatch", [ci, ai])}
}

# METADATA
# title: Allocation mode matches selected Offer
# description: Requires the selected Offer to declare the same allocationMode as each Hospitality Commitment allocation.
# scope: rule
# custom:
#   ion_rule_id: ION-R3-HSP-0005
#   sector: hospitality
#   actions:
#   - select
#   - on_select
#   - init
#   - on_init
#   - confirm
#   - on_confirm
#   - status
#   - on_status
#   - update
#   - on_update
#   - cancel
#   - on_cancel
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#   - schema/extension/hospitality/HospitalityCommitment/v1/attributes.yaml
#   - schema/extension/hospitality/HospitalityOffer/v1/attributes.yaml
#   flow_paths:
#   - flows/hospitality/patterns/event-booking/v1/pattern.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in contract_actions
	some ci, ai
	commitment := input.message.contract.commitments[ci]
	attributes := commitment.commitmentAttributes
	object.get(attributes, "@type", "") == "ion:IONHospitalityCommitment"
	allocation := attributes.allocations[ai]
	not commitment.offer.offerAttributes.allocationMode == allocation.mode
	violation := {"code": "POL_ELIGIBILITY_NOT_MET", "message": sprintf("[ION-R3-HSP-0005] message.contract.commitments[%d].commitmentAttributes.allocations[%d].mode: must match offer.offerAttributes.allocationMode", [ci, ai])}
}
