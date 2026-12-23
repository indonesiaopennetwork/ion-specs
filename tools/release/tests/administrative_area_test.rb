require "json"
require "minitest/autorun"
require "yaml"

class AdministrativeAreaTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  ADMIN_ATTRIBUTES = File.join(
    ROOT,
    "releases/release2/schema/common/AdministrativeArea/v1/attributes.yaml"
  )
  PROVIDER_ATTRIBUTES = File.join(
    ROOT,
    "releases/release2/schema/extension/trade/TradeProvider/v1/attributes.yaml"
  )
  PROVIDER_EXAMPLE = File.join(
    ROOT,
    "releases/release2/schema/extension/trade/TradeProvider/v1/examples/merchant-provider.json"
  )
  ADMIN_EXAMPLE = File.join(
    ROOT,
    "releases/release2/schema/common/AdministrativeArea/v1/examples/jakarta-service-area.json"
  )
  STOREFRONT_EXAMPLES = File.join(
    ROOT,
    "flows/trade/patterns/storefront/v1/examples"
  )

  GEO_REF = "https://schema.ion.id/release2/schema/vendored/beckn/schemas/GeoJSONGeometry/2.0/attributes.yaml#/components/schemas/GeoJSONGeometry"
  ADMIN_REF = "https://schema.ion.id/release2/schema/common/AdministrativeArea/v1/attributes.yaml#/components/schemas/AdministrativeArea"
  RELEASE3_ADMIN_ATTRIBUTES = File.join(
    ROOT,
    "releases/release3/schema/common/AdministrativeArea/v1/attributes.yaml"
  )
  RELEASE3_ADMIN_EXAMPLE = File.join(
    ROOT,
    "releases/release3/schema/common/AdministrativeArea/v1/examples/jakarta-service-area.json"
  )

  def test_release2_administrative_area_uses_one_address_code_system
    area = YAML.safe_load(File.read(ADMIN_ATTRIBUTES)).dig(
      "components", "schemas", "AdministrativeArea"
    )
    properties = area.fetch("properties")

    assert_equal ["addressCountry"], area.fetch("required")
    assert_equal "ID", area.dig("properties", "addressCountry", "const")
    %w[administrativeCodeSystem provinsiCode kabupatenKotaCode kecamatanCode desaKelurahanCode].each do |name|
      assert_match %r{/Address/v1/attributes\.yaml#.+/properties/#{name}\z},
                   properties.dig(name, "$ref")
    end

    expected_dependencies = %w[provinsiCode kabupatenKotaCode kecamatanCode desaKelurahanCode]
    assert_equal expected_dependencies.sort, area.fetch("dependentRequired").keys.sort
    area.fetch("dependentRequired").each_value do |dependencies|
      assert_equal ["administrativeCodeSystem"], dependencies
    end

    bps, kemendagri = area.fetch("allOf")
    assert_equal "BPS", bps.dig("if", "properties", "administrativeCodeSystem", "const")
    assert_equal "^[0-9]{7}$", bps.dig("then", "properties", "kecamatanCode", "pattern")
    assert_equal "KEMENDAGRI", kemendagri.dig("if", "properties", "administrativeCodeSystem", "const")
    assert_includes kemendagri.dig("then", "properties", "kecamatanCode", "pattern"), "\\."
    assert_equal true, area.dig("properties", "postalCodes", "uniqueItems")

    example = JSON.parse(File.read(ADMIN_EXAMPLE))
    assert_equal "KEMENDAGRI", example.fetch("administrativeCodeSystem")
    assert_equal "31.71", example.fetch("kabupatenKotaCode")
    refute example.key?("kabupatenCode")
  end

  def test_release3_administrative_area_uses_one_address_code_system
    area = YAML.safe_load(File.read(RELEASE3_ADMIN_ATTRIBUTES)).dig(
      "components", "schemas", "AdministrativeArea"
    )
    properties = area.fetch("properties")

    %w[administrativeCodeSystem provinsiCode kabupatenKotaCode kecamatanCode desaKelurahanCode].each do |name|
      assert_match %r{/Address/v1/attributes\.yaml#.+/properties/#{name}\z},
                   properties.dig(name, "$ref")
    end

    expected_dependencies = %w[provinsiCode kabupatenKotaCode kecamatanCode desaKelurahanCode]
    assert_equal expected_dependencies.sort, area.fetch("dependentRequired").keys.sort
    area.fetch("dependentRequired").each_value do |dependencies|
      assert_equal ["administrativeCodeSystem"], dependencies
    end

    bps, kemendagri = area.fetch("allOf")
    assert_equal "BPS", bps.dig("if", "properties", "administrativeCodeSystem", "const")
    assert_equal "^[0-9]{7}$", bps.dig("then", "properties", "kecamatanCode", "pattern")
    assert_equal "KEMENDAGRI", kemendagri.dig("if", "properties", "administrativeCodeSystem", "const")
    assert_includes kemendagri.dig("then", "properties", "kecamatanCode", "pattern"), "\\."

    example = JSON.parse(File.read(RELEASE3_ADMIN_EXAMPLE))
    assert_equal "KEMENDAGRI", example.fetch("administrativeCodeSystem")
    assert_equal "31.71", example.fetch("kabupatenKotaCode")
    refute example.key?("kabupatenCode")
  end

  def test_serviceability_accepts_geo_or_administrative_area
    serviceability = YAML.safe_load(File.read(PROVIDER_ATTRIBUTES)).dig(
      "components", "schemas", "IONTradeProvider", "properties",
      "serviceabilityByCategory", "items"
    )

    required_alternatives = serviceability.fetch("anyOf").map { |entry| entry.fetch("required") }
    assert_includes required_alternatives, ["geo"]
    assert_includes required_alternatives, ["administrativeArea"]
    assert_equal GEO_REF, serviceability.dig("properties", "geo", "$ref")
    assert_equal ADMIN_REF,
                 serviceability.dig("properties", "administrativeArea", "allOf", 0, "$ref")
    refute_includes serviceability.fetch("properties").fetch("locationId"), "required"
  end

  def test_provider_example_keeps_geo_only_and_adds_provider_wide_administrative_area
    entries = JSON.parse(File.read(PROVIDER_EXAMPLE)).fetch("serviceabilityByCategory")
    geo_entry = entries.find { |entry| entry.key?("geo") }
    administrative_entry = entries.find { |entry| entry.key?("administrativeArea") }

    refute_nil geo_entry
    assert_equal "FC-PROVIDER-001", geo_entry.fetch("locationId")
    refute_nil administrative_entry
    refute administrative_entry.key?("locationId")
    assert_equal "ID", administrative_entry.dig("administrativeArea", "addressCountry")
  end

  def test_storefront_discover_filters_crc_serviceability_by_postal_code
    discover = JSON.parse(
      File.read(File.join(STOREFRONT_EXAMPLES, "discover_serviceability.json"))
    )
    expression = discover.dig("message", "intent", "filters", "expression")

    assert_equal "jsonpath", discover.dig("message", "intent", "filters", "type")
    assert_includes expression, '@.categoryId == "TRC-home-garden"'
    assert_includes expression, '@.administrativeArea.postalCodes'
    assert_includes expression, '@ == "12190"'

    %w[catalog_publish.json on_discover.json].each do |name|
      catalog = JSON.parse(File.read(File.join(STOREFRONT_EXAMPLES, name)))
                    .dig("message", "catalogs", 0)
      serviceability = catalog.dig(
        "provider", "providerAttributes", "serviceabilityByCategory", 0
      )

      assert_equal "TRC-home-garden", serviceability.fetch("categoryId"), name
      assert_includes serviceability.dig("administrativeArea", "postalCodes"), "12190", name
    end
  end
end
