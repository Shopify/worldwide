# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## How do I make a good changelog?

### Guiding Principles

- Changelogs are for humans, not machines.
- There should be an entry for every single version.
- The same types of changes should be grouped.
- Versions and sections should be linkable.
- The latest version comes first.
- The release date of each version is displayed.
- Mention whether you follow Semantic Versioning.

### Types of changes

- Added for new features.
- Changed for changes in existing functionality.
- Deprecated for soon-to-be removed features.
- Removed for now removed features.
- Fixed for any bug fixes.
- Security in case of vulnerabilities.

## [Unreleased]

- `Config.configure_i18n` keeps a configured locale that CLDR doesn't know, like `ht`, instead of dropping it from `available_locales`. Such a locale falls back to root data, so apps that configure it no longer get `I18n::InvalidLocale`. [#734](https://github.com/Shopify/worldwide/pull/734)
- Thailand (TH): `Region#zone(name:)` now finds each province by its Thai name, with and without `จังหวัด`, such as `สระบุรี` and `จังหวัดสระบุรี`, in every locale. It also finds `Chumpon`, `Phang Nga`, `Phattalung` and `Suphanburi`, the Latin spellings that Chrome uses.
- Add the Address Components artifact. `bundle exec rake address_components:export` generates `address-components.json` from this gem's region data, with a manifest and a copy of `schema/address-components.schema.json`. The artifact is a public, language-agnostic description of how an address is shaped in each country: its fields, with labels, requiredness (`required`, `optional`, or `configurable` where the merchant's configuration decides) and country-wide fixed values, and its `edit` and `show` layouts for the flat and, where present, structured shape. Nothing is committed; a test generates the artifact and validates it against the schema. See [Address Components](README.md#--address-components). [#709](https://github.com/Shopify/worldwide/pull/709)
- Thailand (TH) accepts 14 postal codes for a second province that they also serve, by adding them to `zips_crossing_provinces`. For example, `30130` is now valid for Saraburi (`TH-19`) as well as Nakhon Ratchasima (`TH-30`). Before, an address in the second province failed postal code validation. Each code still infers the same province. The other codes are `13180`, `13240`, `18220`, `18250`, `18270`, `22160`, `36220`, `58130`, `70190`, `70210`, `71170`, `80240` and `83000`.

---

## [4.0.2] - 2026-12-21

- Türkiye (TR): `Region#zone(name:)` now finds each of the 81 provinces by its Turkish spelling, its ASCII spelling and its Turkish capitals, such as `İzmir`, `Izmir` and `İZMİR`. [#766](https://github.com/Shopify/worldwide/pull/766)
- Calling `Config.configure_i18n` again no longer appends worldwide's locale files to `I18n.load_path` a second time. Before, the repeat call put them after an app's own translation files, so worldwide's translations overrode the app's again, and the load path grew with every call. Entries already in the load path keep their position. [#755](https://github.com/Shopify/worldwide/pull/755)
- `Names.full`, `Names.abbreviated`, `Address#concatenate_address1` and `concatenate_address2`, `split_address1` and `split_address2`, and `TimeZone.all` work outside Rails. Worldwide now requires the ActiveSupport core extensions it uses instead of relying on the app to load them. [#733](https://github.com/Shopify/worldwide/pull/733)

---

## [4.0.1] - 2026-12-11

- Ireland (IE) accepts Eircodes with routing key `N91` (Mullingar) for County Meath (`MH`) as well as Westmeath (`WH`), by adding `N91` to `zips_crossing_provinces`. Before, a Meath address with an N91 Eircode failed postal code validation. An N91 Eircode still infers Westmeath. [#760](https://github.com/Shopify/worldwide/pull/760)
- Fix month and weekday names that omitted inherited CLDR entries for some locales. Missing calendar data now raises a specific error instead of returning a degraded translation. [#732](https://github.com/Shopify/worldwide/pull/732)
- `Region#valid_zip?` runs 1.8 to 2.6 times faster, and `Address#errors` and `Address#normalize` 1.4 to 1.7 times faster: each postal code regex is compiled once instead of on every call, and finding the zone of a postal code no longer builds a hash of every zone. [#721](https://github.com/Shopify/worldwide/pull/721)
- `Address#format` allocates about three times fewer objects and `Address#single_line` about half as many; both run 1.4 to 2.3 times faster. A field value that contains a placeholder such as `{zip}` now stays as written; before, another field's value could replace it. [#722](https://github.com/Shopify/worldwide/pull/722)
- `Address#format` and `Address#single_line` keep `〒` and `様` in field values and additional lines. They still drop the marks of the Japanese format when the zip or last name is blank or excluded, but before they also deleted them from every value, so a company named `様式会社` became `式会社`. [#726](https://github.com/Shopify/worldwide/pull/726)
- `Address#single_line` no longer repeats a Brazilian address when the excluded fields leave its address or zip line first; before, `excluded_fields: [:first_name, :last_name, :company]` printed an address with both address lines filled twice. [#724](https://github.com/Shopify/worldwide/pull/724)
- Postal codes with internal line breaks are preserved and rejected by validation, country suggestions, and zone lookup; leading and trailing line breaks are trimmed during normalization. [#730](https://github.com/Shopify/worldwide/pull/730)
- Ireland (IE) accepts Eircodes with routing key `K67` (Swords and Dublin Airport) for County Meath (`MH`) as well as Dublin (`D`), by adding `K67` to `zips_crossing_provinces`. Before, a Meath address with a K67 Eircode failed postal code validation. A K67 Eircode still infers Dublin. [#759](https://github.com/Shopify/worldwide/pull/759)

---

## [4.0.0] - 2026-12-03

- **Breaking:** Make phonelib an optional dependency, loaded when a `Worldwide::Phone` is created. Applications using phone parsing or address normalization/validation must add `gem "phonelib", "~> 0.8"` to their Gemfile. Other features, including address formatting, no longer require phonelib. [#675](https://github.com/Shopify/worldwide/pull/675)
- Add Inuvik (`America/Inuvik`) to `Worldwide::TimeZone.all` as "(GMT-06:00) Northwest Territories (Inuvik)". Rails 8.2 adds it as "Northwest Territories"; listing it on every Rails version keeps the list the same across versions. `to_rails` still maps it to `America/Regina`. [#697](https://github.com/Shopify/worldwide/pull/697)
- Sierra Leone (SL) uses the leone redenominated in 2022 (SLE) instead of the old leone (SLL), and SLE gets its ISO 4217 numeric code, 925. SLL stays defined. [#714](https://github.com/Shopify/worldwide/pull/714)
- Curaçao (CW) and Sint Maarten (SX) use the Caribbean guilder (XCG), which replaced the Netherlands Antillean guilder (ANG) on 2025-03-31. ANG stays defined. ISO numeric code 532 moves from ANG to XCG, as in ISO 4217 List One: `Worldwide::Currencies.alpha_code_for(532)` returns `"XCG"` instead of `"ANG"`, `numeric_code_for("ANG")` returns `nil`, and `Worldwide.region(code: "CW").currency.numeric_code` stays 532. [#711](https://github.com/Shopify/worldwide/pull/711)
- Kiribati (KI) uses the Australian dollar (AUD), its ISO 4217 currency, instead of `KID`, the Kiribati coins, which have no ISO 4217 code. `KID` stays defined. [#713](https://github.com/Shopify/worldwide/pull/713)
- Jersey (JE) uses the pound sterling (GBP), its ISO 4217 currency, instead of the Jersey pound (JEP), as Guernsey (GG) and the Isle of Man (IM) already do. JEP stays defined. [#717](https://github.com/Shopify/worldwide/pull/717)
- São Tomé and Príncipe (ST) uses the dobra redenominated on 2018-01-01 (STN) instead of the old dobra (STD). STD stays defined. [#712](https://github.com/Shopify/worldwide/pull/712)
- `Zip.outcode` no longer raises `NoMethodError` for an incomplete GG, IM or JE postcode with a two-digit district, such as `GY10` or `IM86`. It checks the district against the GB list of outcodes, which covers these postcodes. [#706](https://github.com/Shopify/worldwide/pull/706)
- `Zip.normalize` returns the postal code unchanged for a region that has no ISO code, such as the world (`001`) or Latin America (`419`), instead of raising `NoMethodError`. [#707](https://github.com/Shopify/worldwide/pull/707)
- Fix Spanish names of Costa Rica's provinces. CLDR gave four of the seven provinces a "Provincia de" prefix and the other three none. All seven now use the plain name, e.g. `Alajuela` instead of `Provincia de Alajuela`. [#743](https://github.com/Shopify/worldwide/pull/743)
- Recognize `Keralam` as an alternate name for Kerala (`IN-KL`). [#751](https://github.com/Shopify/worldwide/pull/751)
- The United Arab Emirates (AE) labels its `district` field "Area", with the same texts as its `neighborhood` field, for its structured address form. Before, `district` fell back to the generic "District" label. Flat and mode 2 forms don't change. [#752](https://github.com/Shopify/worldwide/pull/752)

---

## [3.1.0] - 2026-11-27

- Correct the time zones for Nunavut postal codes in Kitikmeot, Kivalliq, Resolute and Arctic Bay. [#685](https://github.com/Shopify/worldwide/pull/685)
- `Zip.normalize` keeps the hyphen of Moldova (MD) postal codes. `MD-2025`, `MD2025`, `MD 2025`, `md-2025`, `2025MD` and `2025-MD` all become `MD-2025`; before, every form except `2025MD` became `MD2025`. A bare `2025` stays `2025`. [#694](https://github.com/Shopify/worldwide/pull/694)
- Switzerland's and Liechtenstein's `tax_rate` is 0.081, their standard VAT rate since 2024-01-01; both were 0.077. [#723](https://github.com/Shopify/worldwide/pull/723)
- Estonia's `tax_rate` is 0.24 (standard VAT rate since 2025-07-01) and Slovakia's 0.23 (since 2025-01-01); both were 0.2. [#710](https://github.com/Shopify/worldwide/pull/710)
- Strings, arrays and hashes that regions read from `data/regions/*.yml` and `data/country_codes.yml` are now frozen, and equal strings are shared between regions. This also applies to what `Zip.normalize` returns for single-postcode countries and to the codes `Address#normalize` sets. `dup` a value before modifying it in place. [#716](https://github.com/Shopify/worldwide/pull/716)
- Loading the regions takes about 35% less time and allocates about 330,000 fewer objects. [#715](https://github.com/Shopify/worldwide/pull/715)

---

## [3.0.0] - 2026-11-19

- **Breaking:** Greenland, Kyiv and Yangon now use `America/Nuuk`, `Europe/Kyiv` and `Asia/Yangon`, as in Rails 8.1. This applies to the `GL` region's `timezones`, `DeprecatedTimeZoneMapper.to_rails`, the time zone labels and `Worldwide::TimeZone.all`. To match a saved `America/Godthab`, `Europe/Kiev` or `Asia/Rangoon`, pass it through `DeprecatedTimeZoneMapper.to_supported` first. Greenland's label now shows `(GMT-02:00)`. [#687](https://github.com/Shopify/worldwide/pull/687)
- `to_rails("America/Asuncion")` now returns `America/Asuncion` instead of `America/Halifax`, and Asunción has time zone labels. [#687](https://github.com/Shopify/worldwide/pull/687)
- **Breaking:** Require Ruby 3.2 or later. [#687](https://github.com/Shopify/worldwide/pull/687)

---

## [2.4.0] - 2026-11-18

- Add `Region#has_code?`, `Region#has_name?`, `Region#has_handle?`, `Region#neighbor?` and `Region#valid_zone_zip?`, for matching a zone by code, by name and by zip, and `Util.utf8_handle` and `Util.ascii_casecmp_substring?`, which they use. `valid_zone_zip?` checks a province's own `zip_prefixes`. `valid_zip?` is unchanged: it infers one province from the zip, so it can differ for a shared prefix or a zip shorter than a prefix. [#682](https://github.com/Shopify/worldwide/pull/682)
- `Zip.normalize` no longer drops letters from a complete GB-style postcode that has extra characters after it, for example `"E1 6AN 1AA"`. `Zip.outcode` no longer raises `NoMethodError` for such input in GG, IM and JE. [#683](https://github.com/Shopify/worldwide/pull/683)
- `Zip.find_country` gives no suggestion for a postal code that has no uppercase letters when no country matches the alleged country, and treats a blank country code like `nil` instead of raising `ArgumentError`. [#683](https://github.com/Shopify/worldwide/pull/683)
- Add tests and fixtures that check which postal codes are valid for each country. [#683](https://github.com/Shopify/worldwide/pull/683)

---

## [2.3.0] - 2026-11-18

- Add an `AGENTS.md` contribution guide and document when contributors need a changelog entry. [#686](https://github.com/Shopify/worldwide/pull/686)
- Add the `postal:codes:import`, `postal:codes:check` and `postal:codes:zone_check` rake tasks. They build and check the `zip_prefixes` and `zips_crossing_provinces` data in `data/regions/<CC>.yml`. [#680](https://github.com/Shopify/worldwide/pull/680)
- Correct Gabon's default currency from XOF to XAF, as listed in [ISO 4217](https://www.six-group.com/dam/download/financial-information/data-center/iso-currrency/lists/list-one.xml). XOF remains supported. [#684](https://github.com/Shopify/worldwide/pull/684)

---

## [2.2.0] - 2026-11-12

- The Italian province of Sulcis Iglesiente now uses its current official code `SU`. `CI` stays as a code alternate, so lookups by `CI` still resolve, but `zone.code` now returns `SU`. Its ISO code stays `IT-CI` to keep CLDR's Sulcis Iglesiente names (CLDR's `itsu` is the former Sud Sardegna). [#667](https://github.com/Shopify/worldwide/pull/667)

---

## [2.1.0] - 2026-11-10

- Accept Panama's 10-character postal codes (`XXXXX-XXXXX`, for example `ADC96-M8H44`), as well as the 4-digit codes. `Zip.normalize` puts the hyphen after the 5th character. [#678](https://github.com/Shopify/worldwide/pull/678)
- Add street-first `address1` formats for AR, AT, BE, BR, CH, CL, CZ, ES, FI, HU, MX, NO, PT, SE, and UY.
- Add the XCG (Caribbean guilder) currency, which replaced ANG in Curaçao and Sint Maarten on 2025-03-31. XCG has English, Dutch and Spanish names, the symbol `Cg` and 2 decimal places. ANG is unchanged and still available. XCG has no numeric code yet, because ISO gives it 532, the code ANG uses, so `Worldwide::Currencies.alpha_code_for(532)` still returns `"ANG"`.

---

## [2.0.1] - 2026-10-27

- Dependabot now groups minor and patch updates into one pull request per ecosystem (bundler, npm, GitHub Actions) and limits open pull requests to 5. [#655](https://github.com/Shopify/worldwide/pull/655)
- Fix `Worldwide::Locale#name` and `#endonym` returning the result of their first call on the same object, even when later calls asked for a different `locale:` or `context:`. Because `Worldwide.locale(code:)` reuses objects, `Worldwide.locale(code: "de").name(locale: :en)` could return `allemand` after an earlier French call. [#658](https://github.com/Shopify/worldwide/pull/658)
- Fix `Worldwide::Locale#script` returning `Cyrl` for bare `sr`, `sr-RS`, `sr-BA` and `sr-XK`, whose CLDR data has been Serbian Latin since 2.0.0. The data patch step now also maps `sr` to `sr_Latn_RS` in the likely subtags, so these locales report `Latn`. `sr-Cyrl` and its regional variants still report `Cyrl`. [#657](https://github.com/Shopify/worldwide/pull/657)

---

## [2.0.0] - 2026-10-27

- **Breaking:** The bare `sr` locale now uses Serbian Latin instead of Cyrillic for CLDR data and date/time formats. Use `sr-Cyrl` to retain Cyrillic output; `sr-Latn` remains Latin. This reintroduces [#631](https://github.com/Shopify/worldwide/pull/631) for the 2.0.0 release after the 1.x compatibility restoration in [#645](https://github.com/Shopify/worldwide/pull/645). [#647](https://github.com/Shopify/worldwide/pull/647)

---

## [1.31.2] - 2026-10-22

- Fix Catalan names of Spain's provinces. They now drop the inconsistently capitalized "província de" prefix and the `²` markers CLDR uses for duplicate names, e.g. `Alacant` instead of `província d’Alacant` and `Illes Balears` instead of `Illes Balears²`. [#651](https://github.com/Shopify/worldwide/pull/651)

---

## [1.31.1] - 2026-10-19

- Add name alternates for Malaysian states and federal territories, so that zone lookup recognizes forms like `Wilayah Persekutuan Kuala Lumpur`, `W.P. Labuan` and `Selangor Darul Ehsan`. [#649](https://github.com/Shopify/worldwide/pull/649)

---

## [1.31.0] - 2026-10-16

- Revert the bare `sr` locale to Serbian Cyrillic, as it was before 1.30.3. 1.30.3 made `sr` Latin by mistake, which is a breaking change; it will return in 2.0.0. `sr-Latn` and `sr-Cyrl` are unchanged. The `sr` address labels and time zone names added in 1.30.3 stay; they are in Latin script and replace English fallbacks. [#645](https://github.com/Shopify/worldwide/pull/645)
- Add `format_structured` and `address_line_components` to `Worldwide::Region`: the structured address layout (`edit`/`show`, using the `{streetName}` `{streetNumber}` `{line2}` `{district}` `{subdistrict}` tokens) and the declared components with their `required` flags, for BR, KW, PA, PE and PH. [#623](https://github.com/Shopify/worldwide/pull/623)

---

## [1.30.3] - 2026-10-16

- **Breaking (released in a patch by mistake, reverted in the next release):** The bare `sr` locale is now Serbian in Latin script across all CLDR data (dates, numbers, lists, region and time zone names, plural rules). Upstream CLDR treats `sr` as Cyrillic; the data patch step now copies CLDR's `sr` to `sr-Cyrl` and `sr-Latn` to `sr`, and reparents so `sr-Latn` falls back to `sr` and `sr-Cyrl` falls back to `root`. Callers who relied on `sr` producing Cyrillic output must request `sr-Cyrl` explicitly. [#631](https://github.com/Shopify/worldwide/pull/631)
- Add buyer translations of region address data, hand-translated strings, and time zone names for `bn`, `ca`, `et`, `eu`, `gl`, `gu`, `ka`, `lv`, `mr`, `sr`, `ta`, `te`, and `uk`. [#629](https://github.com/Shopify/worldwide/pull/629)
- Add Germany's street-first `address1` format so street addresses follow the country's `street + house number` convention.

### Fixed

- Use "Región Metropolitana de Santiago" instead of "Santiago" for Chile's Metropolitan Region (CL-RM) in Spanish.

---

## [1.30.2] - 2026-10-14

- Remove the `America/Rainy_River` override to Chicago so TZInfo follows IANA timezone data, which aligns northwestern Ontario with Manitoba on permanent UTC-5 from November 1, 2026. Map its Rails-compatible fallback to `America/Bogota`, matching Winnipeg.
- Add translations for the four Canadian time zones in 13 more languages. [#628](https://github.com/Shopify/worldwide/pull/628)
- Add `bn`, `ca`, `et`, `eu`, `gl`, `gu`, `ka`, `lv`, `mr`, `sr`, `ta`, `te`, and `uk` to `translation.yml` target languages so the Translation Platform generates localizations of the region address data [#611](https://github.com/Shopify/worldwide/pull/611)

---

## [1.30.1] - 2026-10-08

- Normalize `America/Rainy_River` to `America/Chicago` to preserve Central Time clock changes.

## [1.30.0] - 2026-10-07

- Add Vancouver, Whitehorse, Edmonton, and Winnipeg to `Worldwide::TimeZone.all` with localized labels, permanent-offset ordering, and Rails-compatible legacy mappings. [#625](https://github.com/Shopify/worldwide/pull/625)

## [1.29.0] - 2026-09-29

- Add `contains_email` error messages to every address field that has a `contains_url` message, including the country-specific overrides for relabeled neighborhood and district fields, so address validators can tell buyers a field can't hold an email address. [#618](https://github.com/Shopify/worldwide/pull/618)

---

## [1.28.2] - 2026-09-25

- Add the missing `2061` postcode to Australia's example address and correct its suburb to Kirribilli. [#606](https://github.com/Shopify/worldwide/pull/606)
- Remove the Brazilian `address1_regex` pattern that split a comma-delimited building number followed by a complement keyword, added in 1.26.3. [#613](https://github.com/Shopify/worldwide/pull/613)

---

## [1.28.1] - 2026-09-23

- Accept `USDC` as the only supported non-ISO currency code, while malformed and other unknown codes stay out of the currency cache. [#607](https://github.com/Shopify/worldwide/pull/607)
- Apply CLDR fallbacks for hosts that read `I18n.fallbacks` from `Thread.current`, which stopped seeing them in 1.25.6. [#607](https://github.com/Shopify/worldwide/pull/607)

---

## [1.28.0] - 2026-09-21

- Add `Region#iso_3166_code_assigned?` to distinguish currently assigned ISO 3166-1 alpha-2 codes from other region codes. [#598](https://github.com/Shopify/worldwide/pull/598)
- Reject malformed currency codes before caching. [#596](https://github.com/Shopify/worldwide/pull/596)
- Add IE Eircode routing keys `N39` (Longford) and `N41` (Carrick-on-Shannon) to each other's `zips_crossing_provinces` entries, so both are valid for Longford and Leitrim. [#601](https://github.com/Shopify/worldwide/pull/601)
- Avoid retaining unknown locale codes in the global locale cache. [#597](https://github.com/Shopify/worldwide/pull/597)
- Avoid excessive backtracking in Dutch address fallback parsing. [#599](https://github.com/Shopify/worldwide/pull/599)

---

## [1.27.0] - 2026-09-11
- Add the 81 province (il) zones for Türkiye (`TR-01`..`TR-81`), staged behind `ignore_provinces` and `hide_provinces_from_addresses`. Each zone carries its plaka number as a `zip_prefix`, so a province can be inferred from the postal code. Address forms and validation are unchanged until the flags are removed.

---

## [1.26.3] - 2026-09-01
- Select CLDR storage based on i18n's config behavior instead of Ruby's Fiber API. [#586](https://github.com/Shopify/worldwide/pull/586)
- No longer require building number for Chile. [#585](https://github.com/Shopify/worldwide/pull/585)

---

## [1.26.2] - 2026-08-05
- Fix `address1_regex` for NL/BE/DE so house numbers with uppercase unit letters (`Voltastraat 2 A`), hyphenated ranges (`Philippusweg 3-5`), roman-numeral suffixes (`Kerkstraat 12-II`), and NL streets starting with an ordinal (`1e Helmersstraat 5`) split correctly instead of dumping the whole value into `streetName`. [#565](https://github.com/Shopify/worldwide/pull/565)

---

## [1.26.1] - 2026-07-29
- Add IE Eircode routing key `H16` (Cootehill) to `zips_crossing_provinces` so it is valid for both Cavan and Monaghan. [#562](https://github.com/Shopify/worldwide/pull/562)

## [1.26.0] - 2026-07-22
- Add `Worldwide::BusinessNames.abbreviated` for script-aware abbreviation of a single business name string. [#538](https://github.com/Shopify/worldwide/pull/538) [#553](https://github.com/Shopify/worldwide/pull/553)
- Add `Worldwide::Names.abbreviated` to abbreviate personal names by script. [#539](https://github.com/Shopify/worldwide/pull/539)
- Fix trailing whitespace in formatted Japanese addresses when the postal code is blank or excluded. [#548](https://github.com/Shopify/worldwide/pull/548)
- Fix `Address#format` dropping backslash sequences (e.g. `\2`) in field values. [#533](https://github.com/Shopify/worldwide/pull/533)

## [1.25.6] - 2026-07-21
- Bump i18n from 1.14.1 to 1.15.2 (now required as `>= 1.15`) and update `Cldr.with_cldr` to mirror i18n's fiber-aware config and fallbacks storage so the CLDR config still applies on Ruby 3.2+. [#540](https://github.com/Shopify/worldwide/pull/540)

## [1.25.5] - 2026-07-14
- Fix Nova Scotia HST rate from 15% to 14% [#529](https://github.com/Shopify/worldwide/pull/529)

## [1.25.4] - 2026-07-08
- Update translations: buyer [#523](https://github.com/Shopify/worldwide/pull/523)

## [1.25.3] - 2026-07-08
- Add `ar`, `he`, and `ur` to `translation.yml` target languages so the Translation Platform generates RTL localizations of the region address data [#519](https://github.com/Shopify/worldwide/pull/519)
- Fixed: format Urdu (`ur`) percentages with a trailing % sign in numeric layout order (e.g. `2%` instead of `%2`), matching the existing Hebrew behaviour. [#518](https://github.com/Shopify/worldwide/pull/518)

## [1.25.2] - 2026-07-02
- Bump phonelib from 0.10.17 to 0.10.22 to pick up updated libphonenumber metadata.

## [1.25.1] - 2026-05-26
- Update postal code expectations in Portugal to require seven digit postal code (XXXX-XXX) [#493](https://github.com/Shopify/worldwide/pull/493)

## [1.25.0] - 2026-05-22
  - Add district and subdistrict address fields, labels, and validation messages.

## [1.24.2] - 2026-04-27
- Update CLDR subdivision names for IT-OT (Gallura Nord-Est Sardegna) and IT-CI (Sulcis Iglesiente) in `:en`, `:it`, and `:de` only; other locales remain on stale upstream CLDR pending an upstream fix [#458](https://github.com/Shopify/worldwide/pull/458)

## [1.24.1] - 2026-04-15
- Update zips_crossing_provinces in IE [#454](https://github.com/Shopify/worldwide/pull/454)

## [1.24.0] - 2026-04-13
- Update IT Sardinian provinces and zip prefixes [#451](https://github.com/Shopify/worldwide/pull/451)

## [1.23.2] - 2026-03-26
- Add zip code prefix support for Ireland (IE) [#440](https://github.com/Shopify/worldwide/pull/440)

## [1.23.1] - 2026-03-25
- Bump phonelib from 0.8.7 to 0.10.17, fixing phone validation for newly allocated number prefixes (e.g. Saudi Arabia `57x`)
- Bump mocha from 2.0.2 to 3.1.0 for compatibility with newer minitest

---
## [1.23.0] - 2026-03-12
- Mark 17 countries as tax-inclusive: AR, CL, CO, EG, ID, IL, KZ, MX, PE, PH, QA, SA, KR, TW, TH, AE, VN [#438](https://github.com/Shopify/worldwide/pull/438)

---
## [1.22.0] - 2026-03-09
- Add CLDR unit formatting support for 12 new measurement categories: area, duration, electric, energy, frequency, light, power, pressure, speed, temperature, digital, and graphics (~50 new unit keys with locale-aware formatting) [#436](https://github.com/Shopify/worldwide/pull/436)
- Fix `patch_units_file` to handle CLDR alias references stored as Symbols in `root` locale [#436](https://github.com/Shopify/worldwide/pull/436)

## [1.21.3] - 2026-01-26
- Add `address1` and `address1_with_unit` formatting keys for NL [#427](https://github.com/Shopify/worldwide/pull/427)

## [1.21.2] - 2026-01-22
- Update Israel VAT rate from 17% to 18%

## [1.21.1] - 2026-01-13
- Fix GB postal code regex to reject invalid outward code formats (AA99A, A99A) that were incorrectly accepted (e.g., "KT11X 2JH")
- Fix LU postal code regex to allow zero as first digit for packstation addresses (e.g., "0692")

## [1.21.0] - 2025-10-14
- Bulgaria to start using EUR as its official currency as of Jan 1, 2026 [#413](https://github.com/Shopify/worldwide/pull/413)

## [1.20.1] - 2025-10-14
- Patch pt subdivisions to remove superscript marker on Spanish provinces [#392](https://github.com/Shopify/worldwide/pull/392)

## [1.20.0] - 2025-10-15
- Add has_provinces? method to Region [#396](https://github.com/Shopify/worldwide/pull/396)

## [1.19.0] - 2025-10-15
- Add new method zip_type to determine if a postal code is `NUMERIC`, `ALPHANUMERIC`, or `NUMERIC_AND_PUNCTUATION`[#395](https://github.com/Shopify/worldwide/pull/395)

## [1.18.0] - 2025-10-08
- Fix broken CLDR data rake tasks [#389](https://github.com/Shopify/worldwide/pull/389)
- Read paths files in `configure_i18n` instead of at module initialization (ibid.)
- Regenerate files to include minor translation updates from previously released changes (ibid.)
- Add CI for CLDR data rake tasks (ibid.)
- Add Traditional Chinese translations for Chinese provinces and subdivisions of Taiwan [#390](https://github.com/Shopify/worldwide/pull/390)

## [1.17.5] - 2025-07-31
- Update Romania VAT rate from 19% to 21% [#379](https://github.com/Shopify/worldwide/pull/379)
- Add iana_to_rails_time_zone mapping for America/Coyhaique [#378](https://github.com/Shopify/worldwide/pull/378)

## [1.17.4] - 2025-07-02
- Remove postal codes requirement for Romania [#375](https://github.com/Shopify/worldwide/pull/375)

## [1.17.3] - 2025-06-23
- Require postal codes in Romania [#368](https://github.com/Shopify/worldwide/pull/368)

## [1.17.2] - 2025-06-18
- Add name formatter translations for missing languages [#367](https://github.com/Shopify/worldwide/pull/367)
- Update South Africa to be considered Tax Inclusive [#352](https://github.com/Shopify/worldwide/pull/352)

## [1.17.1] - 2025-06-06
- Require postcodes and update regex in MT [#354](https://github.com/Shopify/worldwide/pull/354)
- Introduce name_alternates for NZ regions [#357](https://github.com/Shopify/worldwide/pull/357)

## [1.17.0] - 2025-02-27
- Add has_cities? method to regions [#331](https://github.com/Shopify/worldwide/pull/331)
- Update known zip prefixes for Portugal (PT) [#332]https://github.com/Shopify/worldwide/pull/332
- Allow zone lookup by partial zip if country hides provinces [#332]https://github.com/Shopify/worldwide/pull/332
- Add `has_zip_prefixes?` and `neighbors` methods to Region [#332]https://github.com/Shopify/worldwide/pull/332

## [1.16.0] - 2025-02-17
- Add `ignore_provinces` to regions [#329](https://github.com/Shopify/worldwide/pull/329)

## [1.15.2] - 2024-12-27
- Update Indonesia tax rate to 12%

## [1.15.1] - 2024-12-20
- Set Malaysia and Singapore as tax_inclusive [#323](https://github.com/Shopify/worldwide/pull/323)
- Update or correct example zips [#324](https://github.com/Shopify/worldwide/pull/324)
- Correct zip regex patterns and make them Javascript-compatible [#325](https://github.com/Shopify/worldwide/pull/325)
---

## [1.15.0] - 2024-12-16
- Add zip requirement and tax inclusive methods to country regions [#320](https://github.com/Shopify/worldwide/pull/320)
- Set Ireland (IE) zip as a required address field [#321](https://github.com/Shopify/worldwide/pull/321)

## [1.14.4] - 2024-12-12
- Speed up configure_i18n by precomputing paths and indexing descendants [#316](https://github.com/Shopify/worldwide/pull/316)
- Update BV phone number prefix to 47 (Norway) [#318](https://github.com/Shopify/worldwide/pull/318)
- Update Finland's (FI) tax rate [#319](https://github.com/Shopify/worldwide/pull/319)

## [1.14.3] - 2024-12-02
- Add street_number.missing_building_number messages [#313](https://github.com/Shopify/worldwide/pull/313)

## [1.14.2] - 2024-11-11
- Update translations [#303](https://github.com/Shopify/worldwide/pull/303)

## [1.14.1] - 2024-11-08
- Improve Worldwide::Config.configure_i18n performance [#301](https://github.com/Shopify/worldwide/pull/301)

## [1.14.0] - 2024-11-07
- Add example_city_zip and priority accessors to Regions [#298](https://github.com/Shopify/worldwide/pull/298)
- Add tax_type accessor to Regions [#299](https://github.com/Shopify/worldwide/pull/299)

## [1.13.0] - 2024-11-06
- Add `zip_prefixes` for Spain. [#295](https://github.com/Shopify/worldwide/pull/295)
- Move expensive resource initialization into an explicit `eager_load!` namespace method
[#297](https://github.com/Shopify/worldwide/pull/297)

## [1.12.1] - 2024-10-15
- Update BR address1_regex to remove lookbehinds [#](https://github.com/Shopify/worldwide/pull/)

## [1.12.0] - 2024-10-11
- Update Address splitting methods to split on the first delimiter [#291](https://github.com/Shopify/worldwide/pull/291)

## [1.11.1] - 2024-10-02
- Configure regexp timeout in Worldwide#Phone [#290](https://github.com/Shopify/worldwide/pull/290)

## [1.11.0] - 2024-10-02
- Add address1_regex to regions [#281](https://github.com/Shopify/worldwide/pull/281)
- Add address1_regex for BE, CL, MX, ES, IL [#282](https://github.com/Shopify/worldwide/pull/282)
- Add address1_regex for DE [#286](https://github.com/Shopify/worldwide/pull/286)
- Update legacy timezone mappings for Europe/Kiev [#288](https://github.com/Shopify/worldwide/pull/288)


## [1.10.0] - 2024-09-16
- Add alternate Arabic names for UAE zones [#283](https://github.com/Shopify/worldwide/pull/283)

## [1.9.0] - 2024-08-12
- add support for additional address fields streetName, streetNumber in DE [#273](https://github.com/Shopify/worldwide/pull/273)
- set additional_field neighborhood as required in BR [#279](https://github.com/Shopify/worldwide/pull/279)


## [1.8.0] - 2024-08-09
- Bump Ruby to 3.3.1; drop support for 3.0.x [#264](https://github.com/Shopify/worldwide/pull/264)
- Add support for partial zip matching for SG [#271](https://github.com/Shopify/worldwide/pull/271)

## [1.7.5] - 2024-08-01
- Update legacy timezone mappings for America/Indianapolis and Asia/Calcutta [#267](https://github.com/Shopify/worldwide/pull/267)

## [1.7.4] - 2024-08-01
- Nothing, released by mistake.

## [1.7.3] - 2024-07-30
- Update NZ postcode prefixes [#265](https://github.com/Shopify/worldwide/pull/265)

## [1.7.2] - 2024-07-25
- Associates Kosovo with Southern Europe [#216](https://github.com/Shopify/worldwide/pull/261)

## [1.7.1] - 2024-07-25
- Update iana_to_rails_time_zone mappings for 11 tz's, add time zone data consistency tests[#259](https://github.com/Shopify/worldwide/pull/259)
- Add consistency test for default and optional field labels [#258](https://github.com/Shopify/worldwide/pull/258)

## [1.7.0] - 2024-07-17
- Introduce example_address to the worldwide region, update country ymls [#257](https://github.com/Shopify/worldwide/pull/257)

## [1.6.2] - 2024-07-10

- Improve tests related to building number requiredness [#249](https://github.com/Shopify/worldwide/pull/249)
- Update Dutch translations for street_number [#236](https://github.com/Shopify/worldwide/pull/236)

## [1.6.1] - 2024-07-03
- Move Units constants `SUPPORTED_HUMANIZATIONS` and `MEASUREMENT_KEYS` to `Worldwide.units.supported_humanizations` and `Worldwide.units.measurement_keys` [#240](https://github.com/Shopify/worldwide/pull/240)
- Allow house numbers on address2 for Japan [#245](https://github.com/Shopify/worldwide/pull/245)

## [1.6.0] - 2024-06-21
- Support multiple script-based address concatenation rules for each country [#224](https://github.com/Shopify/worldwide/pull/224)
- Fixed a typo in list of supported scripts from `Latn` to `Latin`

## [1.5.0] - 2024-06-17
- Make street number optional in CL [#228](https://github.com/Shopify/worldwide/pull/228)

## [1.4.1] - 2024-06-17
- Add translations for neighborhood error strings in AE, CR, KW, PA, PE, SA [#220](https://github.com/Shopify/worldwide/pull/220)

## [1.4.0] - 2024-06-14
- Add localized error strings for neighborhood in AE, CR, KW, PA, PE, SA [#215](https://github.com/Shopify/worldwide/pull/215)
- Change delimiter from Non-Breaking Space to Word Joiner [#221](https://github.com/Shopify/worldwide/pull/221)

## [1.3.1] - 2024-06-11
Patch release containing many non-english translation updates

## [1.3.0] - 2024-06-10

- Update translations for neighborhood too_long error message, add translations for localized neighborhood errors in MX, PH [#191](https://github.com/Shopify/worldwide/pull/191)
- Generate concatenated address1/2 values when some additional field values are present [#199](https://github.com/Shopify/worldwide/pull/199)
- update street_name and street_number too_long error message [#203](https://github.com/Shopify/worldwide/pull/203)
- Additional field definitions in AE, CR, KW, PA, PE, SA, updated decorators for PH, VN  [#206](https://github.com/Shopify/worldwide/pull/206)
- All error messages now contain an `_instructional` and `_informative` key. If the `Worldwide::Field::error` method is called with a `code` that does not end in either `_instructional` or `_informative`, the `Worldwide::Field::error` method will append `_instructional` to the `code` and returns this error message. [#205](https://github.com/Shopify/worldwide/pull/205)

## [1.2.0] - 2024-06-05

- Merge duplicate language definition on some region yaml files to restore missing languages; `NO` adds "en" and "nb", `SA` adds "en", SG does not change [#188](https://github.com/Shopify/worldwide/pull/188)
- updated format_extended for TW VN [#187]https://github.com/Shopify/worldwide/pull/187)
-  Add IANA timezone to rails timezone mappings [#194](https://github.com/Shopify/worldwide/pull/194)

## [1.1.0] - 2024-06-04

- Add support for `_instructional` and `_informative` error message types. Fields without an `_instructional` error
translation key, will fall back to their previous field's error message [#140](https://github.com/Shopify/worldwide/pull/140)

## [1.0.0] - 2024-05-30

- update neighborhood too_long error message, add MX, PH neighborhood labels [#182](https://github.com/Shopify/worldwide/pull/182)

## [0.15.0] - 2024-05-30

- Created npm package `@shopify/worldwide` (see [README.md](./lang/typescript/README.md)) [#167](https://github.com/Shopify/worldwide/pull/167)
- Update additional_address_fields and introduce combined_address_format definitions, introduce Region#{field}_required? methods for street_name, street_number, and neighborhood [#177](https://github.com/Shopify/worldwide/pull/177)

## [0.14.0] - 2024-05-29

- Add support for a line2 address field [#173](https://github.com/Shopify/worldwide/pull/173)
- Re-add city to UAE address form and disable city autofill [#175](https://github.com/Shopify/worldwide/pull/175)

## [0.13.0] - 2024-05-27

- Add Address#split_address1 and Address#split_address2 methods [#165](https://github.com/Shopify/worldwide/pull/165)
- Add Address#concatenated_address1 and Address#concatenated_address2 methods [#158](https://github.com/Shopify/worldwide/pull/158)
- Updated root translation keys for regional locales `bg-BG`, `hr-HR`, `lt-LT`, `ro-RO`, `sk-SK`, `sl-SI`  to the base locale (e.g. `bg`) [#164](https://github.com/Shopify/worldwide/pull/164).
- Remove city from UAE address form and enable city autofill [#159](https://github.com/Shopify/worldwide/pull/159)
- Support additional fields in IL, update streetNumber and neighborhood requirement for BE, CL, ES, MX [#166](https://github.com/Shopify/worldwide/pull/166)

## [0.12.2] - 2024-05-21

- Add missing `address1` and `address1_with_unit` formatting keys for GB [#160](https://github.com/Shopify/worldwide/pull/160).

## [0.12.1] - 2024-05-17
- Use `>=` instead of `~>` for `activesupport` in `.gemspec` [#156](https://github.com/Shopify/worldwide/pull/156)

## [0.12.0] - 2024-05-15

- Add pry-byebug gem [#149](https://github.com/Shopify/worldwide/pull/149)
- Introduce additional_address_fields to Region class and define them for BE, BR, CL, CO, ES, ID, MX, NL, PH, TR, VN [#148](https://github.com/Shopify/worldwide/pull/148)
- Define format_extended attribute on 12 country regions [#150](https://github.com/Shopify/worldwide/pull/150)

## [0.11.1] - 2024-05-13

- Handle blank strings for Region, country_code parameter in Zip normalization
  [#138](https://github.com/Shopify/worldwide/pull/138)
- Reposition zip in NF show: format to come after country, not before city. [#142](https://github.com/Shopify/worldwide/pull/142)
- Allow building number on address2 for CH [#143](https://github.com/Shopify/worldwide/pull/143)
- Attempt to fix stringio incompatibility with Ruby 3.3 (deployment error) [#145](https://github.com/Shopify/worldwide/pull/145)

## [0.11.0] - 2024-04-11

- Add country_prefix to phone [#133](https://github.com/Shopify/worldwide/pull/133)
- Add autofill_city to region [#132](https://github.com/Shopify/worldwide/pull/132)
- Re-introduce city from UAE address form and disable city autofill [#131](https://github.com/Shopify/worldwide/pull/131)
- Add translations for regionalized zip_unknown_for_address, province_unknown_for_address [#125](https://github.com/Shopify/worldwide/pull/125), [#126](https://github.com/Shopify/worldwide/pull/126)
- Remove city from UAE address form and enable city autofill [#127](https://github.com/Shopify/worldwide/pull/127)
- Add logic for known-to-exist extant outcodes for GB [#136](https://github.com/Shopify/worldwide/pull/136)

## [0.10.3] - 2024-03-14

- Add regional language for zip_unknown_for_address, province_unknown_for_address. Remove error message for zip_unknown_for_street_and_city [#121](https://github.com/Shopify/worldwide/pull/121)
- Fix broken CLDR `import`/`patch`/`generate` rake tasks [#119](https://github.com/Shopify/worldwide/pull/119)
- Patch El Salvador department names, standardizing on not including "department of" [#120](https://github.com/Shopify/worldwide/pull/120)

---

## [0.10.2] - 2024-03-12

- Add translations for address line 1, 2 concern messages [#115](https://github.com/Shopify/worldwide/pull/115), [#116](https://github.com/Shopify/worldwide/pull/116)
- Make new concern messages more generic for address line 1, 2 [#114](https://github.com/Shopify/worldwide/pull/114)
- Add localized concern messages when field is unknown for address [#109](https://github.com/Shopify/worldwide/pull/109)

---

## [0.10.1] - 2024-02-27

- Return early if country_code is nil Zip::Normalize [#110](https://github.com/Shopify/worldwide/pull/110)

## [0.10.0] - 2024-02-13

- New UTC long timezone format [#103](https://github.com/shopify/worldwide/pull/103)
- Configure FR to hide provinces from addresses [#101](https://github.com/Shopify/worldwide/pull/101)

## [0.9.0] - 2024-02-05

- Add Thai to the list of scripts identified by `Worldwide::Scripts.identify`. [#96](https://github.com/Shopify/worldwide/pull/96)
- Add translations for address fields with invalid province errors. [#97](https://github.com/Shopify/worldwide/pull/97)

## [0.8.0] - 2024-02-02

- Add translations for address fields with mathematical symbols errors. [#92](https://github.com/Shopify/worldwide/pull/92)
- Enable lookup of Region by alternate name. [#93](https://github.com/Shopify/worldwide/93)
- Allow lookup of EU region using alternate code QUU. [#94](http://github.com/Shopify/worldwide/pull/94)

## [0.7.1] - 2024-02-01

- Patch in a name for CQ (Sark). [#84](https://github.com/Shopify/worldwide/pull/84)
- Patch data related to region 830 (Channel Islands). [#85](https://github.com/Shopify/worldwide/pull/85)
- Patch name of SZ (eSwatini) in Italian. [#86](https://github.com/Shopify/worldwide/pull/86)
- Patch names of HK and MO in zh-TW and zh-Hant. [#87](https://github.com/Shopify/worldwide/pull/87)
- Patch name of GB (United Kingdom) in Suomi. [#88](https://github.com/Shopify/worldwide/pull/88)

## [0.7.0] - 2024-01-31

- Support address field lookup when there is no country code. [#82](https://github.com/Shopify/worldwide/pull/82)

## [0.6.8] - 2024-01-31

- Prefer "SAR" over "SAR China" in Chinese-language names for regions `HK` and `MO`. [#79](https://github.com/Shopify/worldwide/pull/79).
- Add Worldwide::Field.valid_key? method. [#80](https://github.com/Shopify/worldwide/pull/80)

## [0.6.7] - 2024-01-30

- Patch some territory names (BQ, NL, TF, TR) [#77](https://github.com/Shopify/worldwide/pull/77)

## [0.6.6] - 2024-01-25

- Allow building numbers on address2 field for Portugal addresses [#73](https://github.com/Shopify/worldwide/pull/73)

## [0.6.5] - 2024-01-24

- Allow building numbers on address2 field for Polish addresses [#71](https://github.com/Shopify/worldwide/pull/71)

## [0.6.4] - 2024-01-22

- Allow building number in address2 for BE [#70](https://github.com/Shopify/worldwide/pull/70)
- Update Singapore GST in preparation for January 1 2024 increase [#68](https://github.com/Shopify/worldwide/pull/68)

## [0.6.3] - 2023-12-11

- Change HM, TF and GS `group_name` to respective continents based on M49. [#60](https://github.com/Shopify/worldwide/pull/60)

## [0.6.2] - 2023-12-11

- Zone lookup by Hash [#61](https://github.com/Shopify/worldwide/pull/61)

## [0.6.1] - 2023-12-11

- Allow building number in address2 for DK [#53](https://github.com/Shopify/worldwide/pull/53)
- Avoid .present? and .blank? so we don't require Rails [#57](https://github.com/Shopify/worldwide/pull/57)
- (bugfix) Zone lookup by name [#58](https://github.com/Shopify/worldwid/pull/58)

## [0.6.0] - 2023-12-08

- Add localized concern messages for address1 + 2 warnings and address may not exist message [#54](https://github.com/Shopify/worldwide/pull/54)
- Change gem description [#51](https://github.com/Shopify/worldwide/pull/51)

## [0.5.1] - 2023-11-29

- Fix for building_number_required to default to false [#48]

## [0.5.0] - 2023-11-20

- Add support for `Region#associated_continent` to return the containing continent of the region [#43](https://github.com/Shopify/worldwide/pull/43)
- Add more postal code prefixes for KR [#44](https://github.com/Shopify/worldwide/pull/44)
- Add name alternates for the zones of South Korea [#45](https://github.com/Shopify/worldwide/pull/45)
- Add support for Hangul and Arabic script detection, update Latn regexp [#46](https://github.com/Shopify/worldwide/pull/46)

## [0.4.1] - 2023-11-10

- Add support for deprecated timezone Australia/Canberra [#35](https://github.com/Shopify/worldwide/pull/35)
- Add alternate codes for territories [#39](https://github.com/Shopify/worldwide/pull/39)
- Allow building numbers on address2 field for Austrian addresses [#40](https://github.com/Shopify/worldwide/pull/40)
- Add zone name alternates for Italy [#42](https://github.com/Shopify/worldwide/pull/35)

## [0.4.0] - 2023-11-08

- Add region name alternates [#32](https://github.com/Shopify/worldwide/pull/32)
- Cache `Region#parent_name` [#33](https://github.com/Shopify/worldwide/pull/33)
- Use hash tables to look up regions by code [#36](https://github.com/Shopify/worldwide/pull/36)

## [0.3.0] - 2023-11-03

- Add code alternates for Japan [#23](https://github.com/Shopify/worldwide/pull/23)
- Add code alternates for Puerto Rico [#24](https://github.com/Shopify/worldwide/pull/24)
- Record multiple parents per region [#27](https://github.com/Shopify/worldwide/pull/27)
- Add region.building_number_may_be_in_address2 [#28](https://github.com/Shopify/worldwide/pull/28)
- Lookup by parent-child ISO and CLDR codes for dual-status territories
  [#29](https://github.com/Shopify/worldwide/pull/29)
- Handle ISO_CODE only zones lookup [#26](https://github.com/Shopify/worldwide/pull/26)

## [0.2.0] - 2023-11-01

- Add Region#group and Region#group_name [#15](https://github.com/Shopify/worldwide/pull/15)
- Ensure Region#has_zip? returns a boolean for all regions [#17](https://github.com/Shopify/worldwide/pull/17)
- Zip normalization bugfix when parent isocode is not set [#6](https://github.com/Shopify/worldwide/pull/6)
- Update region parent when alternates are defined [#18](https://github.com/Shopify/worldwide/pull/18)
- Add partial matching for Region#valid_zip? [#19](https://github.com/Shopify/worldwide/pull/19)

## [0.1.1] - 2023-10-27

- Fix issue with deploy to rubygems.org failing

[0.1.0] - 2023-10-27

- Initial release of Worldwide
