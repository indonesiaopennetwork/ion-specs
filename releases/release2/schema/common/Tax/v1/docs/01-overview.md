# ION Tax Extension — Overview

Indonesian classification and compliance fields for the inherited
`RetailConsideration.breakup[].taxDetail` object.

## Tax regimes
- **PPN**: standard VAT on all BKP (taxable goods). Current standard rate is 11% (PMK 131/2024 under UU 7/2021 HPP) — implementations MUST source the applicable rate from current DJP/PMK regulation, not hardcode it.
- **PPnBM**: luxury goods tax, applied on top of PPN. Rates vary by category (typical range 10%–75% under current regulations — check DJP for the applicable schedule).
- **PPh22**: income tax on imports and certain purchases. Withheld by buyer. Applicable rate per current PMK.
- **PPh23**: withholding tax on services. Withheld by buyer. Applicable rate per current PMK (higher rate applies for non-NPWP recipients under UU PPh Pasal 23).
- **PPN_FINAL**: final VAT for applicable categories.
- **PBJT**: local tax on specified goods and services. The seller supplies the applicable rate.
- **OTHER**: another seller-declared regime; `taxName` is required.
- **EXEMPT**: a non-taxable transaction. Use it alone with `rate: 0` and a zero tax amount.

The seller is responsible for choosing the applicable regimes and rates. ION
does not define a default or confirm the seller's tax treatment. `taxCategory`
is only for `PPN`. Seller applications should warn before representing `PPH22`
or `PPH23` as a price line, and when a `NON_PKP` provider supplies `PPN`.

## Faktur Pajak
PKP sellers must issue a Faktur Pajak (e-Invoice) for each B2B transaction. The `eFakturRef` field carries the DJP-issued reference number. Format: `XXX.XXX-YY.XXXXXXXX`.

## Inherited calculation fields

Use `rate`, `included`, and `taxableBase` from RetailConsideration v2.1.
The containing breakup entry's `amount` carries the calculated tax amount.
The former parallel fields `taxRate`, `taxIncluded`, `taxBaseAmount`, and
`taxAmount` are no longer part of this pack.
