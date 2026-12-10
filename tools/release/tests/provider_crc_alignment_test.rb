require "json"
require "minitest/autorun"
require "yaml"

class ProviderCrcAlignmentTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  PROVIDER_ATTRIBUTES = File.join(
    ROOT,
    "releases/release2/schema/extension/trade/TradeProvider/v1/attributes.yaml"
  )
  EXAMPLE_ROOT = File.join(
    ROOT,
    "releases/release2/flows/trade/patterns/storefront/v1/examples"
  )

  def test_provider_category_suggestions_use_the_resource_crc_namespace
    provider = YAML.safe_load(File.read(PROVIDER_ATTRIBUTES)).dig(
      "components", "schemas", "IONTradeProvider"
    )
    suggestions = provider.dig("properties", "providerCategories", "x-ion-suggested-values")

    assert_equal %w[TRC-food-bev TRC-fashion TRC-electronics], suggestions
    assert_match(/same TRC-\* identifier space/, provider.dig("properties", "providerCategories", "description"))
    assert_match(
      /same TRC-\* identifier space/,
      provider.dig("properties", "serviceabilityByCategory", "items", "properties", "categoryId", "description")
    )
  end

  def test_storefront_examples_use_provider_crcs_present_on_resources
    %w[catalog_publish.json on_discover.json catalog_publish_VARIANTS.json].each do |name|
      catalogs(JSON.parse(File.read(File.join(EXAMPLE_ROOT, name)))).each do |catalog|
        provider_crcs = catalog.dig("provider", "providerAttributes", "providerCategories") || []
        resource_crcs = Array(catalog["resources"]).map do |resource|
          resource.dig("resourceAttributes", "crc")
        end.compact

        assert provider_crcs.all? { |value| value.start_with?("TRC-") }, name
        assert_empty(provider_crcs - resource_crcs, name)
      end
    end
  end

  private

  def catalogs(value, result = [])
    case value
    when Hash
      result << value if value.key?("provider") && value.key?("resources")
      value.each_value { |child| catalogs(child, result) }
    when Array
      value.each { |child| catalogs(child, result) }
    end
    result
  end
end
