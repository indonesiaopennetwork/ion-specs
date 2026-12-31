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
	not valid_commitment_reference({"offer": {"id": "O1"}}, {"offerRef": "O2"})
}

# ION-R3-HSP-0004
test_duplicate_seats if {
	not valid_seat_count({"seatIds": ["A1", "A1"], "admissions": 2})
}

test_correct_seats if {
	valid_seat_count({"seatIds": ["A1", "A2"], "admissions": 2})
}
