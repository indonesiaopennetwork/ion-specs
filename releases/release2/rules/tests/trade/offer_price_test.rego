package ion.release2.trade.offer_price

import rego.v1

catalog_with_price(price) := {
	"context": {"action": "catalog/publish"},
	"message": {"catalogs": [{"offers": [{
		"id": "OFFER-001",
		"offerAttributes": {
			"@type": "ion:IONTradeOffer",
			"price": price,
		},
	}]}]},
}

valid_full_price := {
	"currency": "IDR",
	"value": 99000,
	"components": [{"type": "UNIT", "currency": "IDR", "value": 99000}],
}

valid_discounted_price := {
	"currency": "IDR",
	"value": 89000,
	"components": [
		{"type": "UNIT", "currency": "IDR", "value": 99000},
		{"type": "DISCOUNT", "currency": "IDR", "value": -10000},
	],
}

test_ION_R2_TRD_0004_accepts_full_price if {
	result := violations with input as catalog_with_price(valid_full_price)
	count(result) == 0
}

test_ION_R2_TRD_0004_accepts_discounted_price if {
	result := violations with input as catalog_with_price(valid_discounted_price)
	count(result) == 0
}

test_ION_R2_TRD_0004_rejects_missing_unit_component if {
	price := {"currency": "IDR", "value": 89000, "components": [{"type": "DISCOUNT", "currency": "IDR", "value": -10000}]}
	result := violations with input as catalog_with_price(price)
	some violation in result
	contains(violation.message, "[ION-R2-TRD-0004]")
}

test_ION_R2_TRD_0004_rejects_duplicate_unit_components if {
	price := {"currency": "IDR", "value": 99000, "components": [
		{"type": "UNIT", "currency": "IDR", "value": 50000},
		{"type": "UNIT", "currency": "IDR", "value": 49000},
	]}
	result := violations with input as catalog_with_price(price)
	count(result) == 1
}

test_ION_R2_TRD_0004_rejects_non_negative_discount if {
	price := object.union(valid_discounted_price, {"components": [
		{"type": "UNIT", "currency": "IDR", "value": 99000},
		{"type": "DISCOUNT", "currency": "IDR", "value": 10000},
	]})
	result := violations with input as catalog_with_price(price)
	count(result) == 1
}

test_ION_R2_TRD_0004_rejects_arithmetic_mismatch if {
	price := object.union(valid_discounted_price, {"value": 88000})
	result := violations with input as catalog_with_price(price)
	count(result) == 1
}

test_ION_R2_TRD_0004_rejects_currency_mismatch if {
	price := object.union(valid_full_price, {"components": [{"type": "UNIT", "currency": "USD", "value": 99000}]})
	result := violations with input as catalog_with_price(price)
	count(result) == 1
}

test_ION_R2_TRD_0004_rejects_other_component_types if {
	price := {"currency": "IDR", "value": 99000, "components": [
		{"type": "UNIT", "currency": "IDR", "value": 90000},
		{"type": "TAX", "currency": "IDR", "value": 9000},
	]}
	result := violations with input as catalog_with_price(price)
	count(result) == 1
}

test_ION_R2_TRD_0004_ignores_unrelated_action if {
	input_value := object.union(catalog_with_price({}), {"context": {"action": "confirm"}})
	result := violations with input as input_value
	count(result) == 0
}

test_ION_R2_TRD_0004_ignores_non_trade_offer if {
	input_value := catalog_with_price({})
	other := object.union(input_value.message.catalogs[0].offers[0].offerAttributes, {"@type": "example:OtherOffer"})
	changed := object.union(input_value, {"message": {"catalogs": [{"offers": [{"offerAttributes": other}]}]}})
	result := violations with input as changed
	count(result) == 0
}
