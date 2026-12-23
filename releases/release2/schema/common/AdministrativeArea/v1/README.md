# AdministrativeArea v1

`AdministrativeArea` identifies an Indonesian administrative or postal area
without representing a household or delivery endpoint. It is intended for
catalogue serviceability, discovery filters, taxation, and similar area-based
rules.

## Shape

| Property | Type | Required | Matching meaning |
|---|---|---|---|
| `addressCountry` | constant `ID` | yes | Restricts the area to Indonesia. |
| `administrativeCodeSystem` | `BPS` or `KEMENDAGRI` | when any administrative code is present | Selects the coding system for every subdivision code in the area. |
| `provinsiCode` | two-digit code | no | Destination province must equal this code. |
| `kabupatenKotaCode` | administrative code | no | Destination kabupaten/kota must equal this code. |
| `kecamatanCode` | administrative code | no | Destination kecamatan must equal this code. |
| `desaKelurahanCode` | administrative code | no | Destination desa/kelurahan must equal this code. |
| `postalCodes` | unique array of five-digit strings | no | Destination postal code must equal any member. |

Fields in one object are cumulative constraints. For example, an area carrying
both `kabupatenKotaCode` and `postalCodes` matches only destinations satisfying the
kabupaten and one of the postal codes.

Administrative codes may stop at any level. When one or more codes are present,
`administrativeCodeSystem` identifies whether all of them use BPS or Kemendagri.
Codes from the two systems must not be mixed in one area.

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
  "administrativeCodeSystem": "KEMENDAGRI",
  "provinsiCode": "31",
  "kabupatenKotaCode": "31.71",
  "postalCodes": ["12180", "12190"]
}
```

## Changelog

| Version | Date | Summary |
|---|---|---|
| v1 | 2026-12-10 | Initial reusable administrative-area shape. |
| v1 draft | 2026-12-22 | Added BPS and Kemendagri code-system selection and optional codes through desa/kelurahan. |
