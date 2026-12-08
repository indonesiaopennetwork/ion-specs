package ion.release2

import data.ion.release2.common.payment
import data.ion.release2.trade.offer_mechanics
import data.ion.release2.trade.offer_price
import data.ion.release2.trade.provider
import data.ion.release2.trade.resource_categorisation
import data.ion.release2.trade.resource_discovery_hints
import data.ion.release2.trade.resource_tags
import data.ion.release2.trade.resource_variants
import rego.v1

violations contains violation if {
	some violation in payment.violations
}

violations contains violation if {
	some violation in offer_price.violations
}

violations contains violation if {
	some violation in offer_mechanics.violations
}

violations contains violation if {
	some violation in provider.violations
}

violations contains violation if {
	some violation in resource_categorisation.violations
}

violations contains violation if {
	some violation in resource_discovery_hints.violations
}

violations contains violation if {
	some violation in resource_tags.violations
}

violations contains violation if {
	some violation in resource_variants.violations
}

result := {
	"valid": count(violations) == 0,
	"violations": [violation | some violation in violations],
}
