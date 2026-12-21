# ion-core/tax/v1

Indonesia-specific extension of the tax detail carried by each tax entry in
`RetailConsideration.breakup[]`.

## Attaches to
`beckn:Consideration.considerationAttributes.breakup[].taxDetail`

See `attributes.yaml` for complete field definitions.

## Canonical monetary fields

The generic monetary fields are inherited from RetailConsideration v2.1:

- `rate` — applicable tax rate as a decimal fraction
- `included` — whether tax is included in the price
- `taxableBase` — amount to which the rate applies

The containing breakup entry's `amount` is the calculated tax amount.
`IONTaxDetail` adds `taxRegime`, the conditional `taxName`, `taxCategory`, and
`eFakturRef`.

## Catalogue tax rules

The seller chooses each applicable regime and rate. ION does not supply a
default rate or certify that choice. For a catalogue Offer breakup:

- use one `TAX` line per applicable tax, with `included: false`;
- use `taxName` when `taxRegime` is `OTHER`;
- use `taxCategory` only with `PPN`;
- use `EXEMPT` alone, with `rate: 0` and a zero tax amount;
- express `PPH22` and `PPH23` only after warning the seller that they are
  withholding regimes; and
- warn when a provider declared as `NON_PKP` supplies a `PPN` line.

See the Trade Consideration
[catalogue calculation model](../../../extension/trade/TradeConsideration/v1/README.md#catalogue-price-and-tax-breakup)
for the normative breakup and rounding rules.

## Used in

[Release 3 Trade flow](../../../../flows/trade/README.md)

## Common rejection reasons

See the shared [Trade error registry](../../../../../../errors/README.md) for the error
codes included in this release.

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-06-02 | Initial release |
| v1 | 2026-12-07 | Added PBJT and OTHER, conditional taxName, and Release 3 catalogue tax semantics |
