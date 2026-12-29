package ion.release2.trade.offer_price

import rego.v1

applicable_actions := {"catalog/publish", "on_discover"}

trade_offer_attributes(offer) := attributes if {
	attributes := object.get(offer, "offerAttributes", {})
	object.get(attributes, "@type", "") == "ion:IONTradeOffer"
}

components_of_type(components, component_type) := [component |
	some component in components
	object.get(component, "type", "") == component_type
]

catalog_price_valid(price) if {
	is_number(price.value)
	currency := object.get(price, "currency", "")
	currency != ""
	components := object.get(price, "components", [])
	units := components_of_type(components, "UNIT")
	discounts := components_of_type(components, "DISCOUNT")
	count(units) == 1
	count(discounts) <= 1
	count(components) == count(units) + count(discounts)
	every component in components {
		is_number(component.value)
		object.get(component, "currency", "") == currency
	}
	every discount in discounts {
		discount.value < 0
	}
	sum([component.value | some component in components]) == price.value
}

# METADATA
# title: Catalogue Offer price components identify list and selling prices
# description: Requires a catalogue Trade Offer price to contain exactly one tax-inclusive UNIT list-price component, at most one negative DISCOUNT component, matching currencies, no other component types, and a component sum equal to the tax-inclusive selling price in price.value.
# scope: rule
# custom:
#   ion_rule_id: ION-R2-TRD-0004
#   sector: trade
#   actions:
#     - catalog/publish
#     - on_discover
#   error_code: POL_ELIGIBILITY_NOT_MET
#   status: active
#   schema_paths:
#     - schema/extension/trade/TradeOffer/v1/attributes.yaml
#   flow_paths:
#     - flows/trade/patterns/storefront/v1/pattern.yaml
#     - flows/trade/patterns/made-to-order/v1/pattern.yaml
#     - flows/trade/patterns/live-commerce/v1/pattern.yaml
#     - flows/trade/patterns/digital-goods/v1/pattern.yaml
#     - flows/trade/patterns/business-procurement/v1/pattern.yaml
#     - flows/trade/patterns/marketplace-inhouse/v1/pattern.yaml
#     - flows/trade/patterns/marketplace-listed/v1/pattern.yaml
#   error_paths: []
#   policy_iris: []
#   config_keys: []
#   data_paths: []
violations contains violation if {
	input.context.action in applicable_actions
	some catalog_index
	catalog := input.message.catalogs[catalog_index]
	some offer_index
	offer := object.get(catalog, "offers", [])[offer_index]
	attributes := trade_offer_attributes(offer)
	price := object.get(attributes, "price", {})
	not catalog_price_valid(price)
	violation := {
		"code": "POL_ELIGIBILITY_NOT_MET",
		"message": sprintf("[ION-R2-TRD-0004] message.catalogs[%d].offers[%d].offerAttributes.price: must contain one UNIT list price and at most one negative DISCOUNT, use the price currency, contain no other component types, and sum exactly to the selling price value", [catalog_index, offer_index]),
	}
}
