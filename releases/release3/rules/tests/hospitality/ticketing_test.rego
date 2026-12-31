package ion.release3.hospitality.ticketing

import rego.v1

# ION-R3-HSP-0001
test_valid_resource if {
	valid_catalog_resource({"crc": "HSC-events"})
}

test_invalid_resource if {
	not valid_catalog_resource({"crc": "HSC-accommodation"})
}

# ION-R3-HSP-0002
test_offer_can_include_non_event_resource if {
	event := {"id": "E1", "resourceAttributes": {"@type": "ion:IONHospitalityResource"}}
	dinner := {"id": "DINNER"}
	valid_catalog_offer({"resources": [event, dinner]}, {"resourceIds": ["DINNER", "E1"]})
}

test_invalid_offer if {
	event := {"id": "E1", "resourceAttributes": {"@type": "ion:IONHospitalityResource"}}
	dinner := {"id": "DINNER"}
	not valid_catalog_offer({"resources": [event, dinner]}, {"resourceIds": ["DINNER", "MISSING"]})
}

# ION-R3-HSP-0003
test_invalid_commitment if {
	event := {"id": "E1", "resourceAttributes": {"@type": "ion:IONHospitalityResource"}}
	not valid_commitment_reference({"offer": {"id": "O1", "resourceIds": ["MISSING"]}, "resources": [{"resource": event}]})
}

# ION-R3-HSP-0004
test_duplicate_seats if {
	not valid_seat_count({"seatIds": ["A1", "A1"], "admissions": 2})
}

test_correct_seats if {
	valid_seat_count({"seatIds": ["A1", "A2"], "admissions": 2})
}

# ION-R3-HSP-0005
mode_test_packet(offer_attributes) := {
	"context": {"action": "select"},
	"message": {"contract": {"commitments": [{
		"offer": {"id": "O1", "resourceIds": ["E1"], "offerAttributes": offer_attributes},
		"resources": [{"resource": {"id": "E1", "resourceAttributes": {"@type": "ion:IONHospitalityResource"}}}],
		"commitmentAttributes": {
			"@type": "ion:IONHospitalityCommitment",
			"allocations": [{"mode": "GENERAL_ADMISSION", "allocationState": "REQUESTED"}],
		},
	}]}},
}

test_matching_allocation_mode if {
	count(violations) == 0 with input as mode_test_packet({"allocationMode": "GENERAL_ADMISSION"})
}

test_mismatched_allocation_mode if {
	some v in violations with input as mode_test_packet({"allocationMode": "EXACT_SEAT"})
	startswith(v.message, "[ION-R3-HSP-0005]")
}

test_missing_offer_allocation_mode if {
	some v in violations with input as mode_test_packet({})
	startswith(v.message, "[ION-R3-HSP-0005]")
}
