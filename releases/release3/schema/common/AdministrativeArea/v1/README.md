# AdministrativeArea v1

`AdministrativeArea` identifies an Indonesian administrative or postal area
without representing a household or delivery endpoint. It is intended for
catalogue serviceability, discovery filters, taxation, and similar area-based
rules.

## Shape

| Property | Type | Required | Matching meaning |
|---|---|---|---|
| `addressCountry` | constant `ID` | yes | Restricts the area to Indonesia. |
| `provinsiCode` | BPS province enum | no | Destination province must equal this code. |
| `kabupatenCode` | four-digit BPS code | no | Destination kabupaten/kota must equal this code. |
| `postalCodes` | unique array of five-digit strings | no | Destination postal code must equal any member. |

Fields in one object are cumulative constraints. For example, an area carrying
both `kabupatenCode` and `postalCodes` matches only destinations satisfying the
kabupaten and one of the postal codes.

The shape intentionally excludes street, building, `rt`, `rw`, receiver, and
delivery-instruction properties from `IONAddress`. Those properties identify a
delivery endpoint and should not be published as serviceability criteria.

## Serviceability use

`IONTradeProvider.serviceabilityByCategory[]` accepts this object through its
`administrativeArea` property. `locationId` remains independent and optional:
when omitted, the area applies provider-wide and the fulfilling provider
location is selected during contracting.

## Example

```json
{
  "addressCountry": "ID",
  "provinsiCode": "BPS-31",
  "kabupatenCode": "3171",
  "postalCodes": ["12180", "12190"]
}
```

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-12-10 | Initial reusable administrative-area shape. |
