require "json"
require "minitest/autorun"

class StorefrontBundleOfferExampleTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  EXAMPLES = File.join(
    ROOT,
    "releases/release2/flows/trade/patterns/storefront/v1/examples"
  )

  def setup
    @catalog = JSON.parse(File.read(File.join(EXAMPLES, "catalog_publish_bundle.json")))
    @quote = JSON.parse(File.read(File.join(EXAMPLES, "on_select_bundle.json")))
  end

  def test_catalog_bundle_resources_match_components
    offer = @catalog.dig("message", "catalogs", 0, "offers", 0)
    attributes = offer.fetch("offerAttributes")
    components = attributes.dig("mechanics", "bundle", "components")
    component_ids = components.map { |component| component.fetch("resourceId") }

    assert_equal "BUNDLE", attributes.fetch("offerType")
    assert_equal offer.fetch("resourceIds").sort, component_ids.uniq.sort
    assert components.all? { |component| component.fetch("quantity").positive? }
    refute attributes.dig("mechanics", "bundle").key?("bundlePrice")
    assert_equal 150000, attributes.dig("price", "value")
  end

  def test_on_select_retains_bundle_components_and_quotes_one_total
    offer = @catalog.dig("message", "catalogs", 0, "offers", 0)
    catalog_components = offer.dig(
      "offerAttributes", "mechanics", "bundle", "components"
    ).to_h { |component| [component.fetch("resourceId"), component.fetch("quantity")] }
    commitment = @quote.dig("message", "contract", "commitments", 0)
    selected_components = commitment.fetch("resources").to_h do |entry|
      [entry.dig("resource", "id"), entry.dig("quantity", "unitQuantity")]
    end
    consideration = @quote.dig(
      "message", "contract", "consideration", 0, "considerationAttributes"
    )

    assert_equal offer.fetch("id"), commitment.dig("offer", "id")
    assert_equal catalog_components, selected_components
    assert_equal offer.dig("offerAttributes", "price", "value"),
                 consideration.fetch("totalAmount")
    assert_equal consideration.fetch("totalAmount"),
                 consideration.fetch("breakup").sum { |line| line.fetch("amount") }
  end
end
