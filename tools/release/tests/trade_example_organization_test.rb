require "json"
require "minitest/autorun"
require "pathname"

class TradeExampleOrganizationTest < Minitest::Test
  MIGRATED_OBJECT_EXAMPLES = {
    "TradeProvider" => %w[cloud-kitchen-provider.json dark-store-provider.json],
    "TradeResource" => %w[electronics-variant.json prepared-food-resource.json],
    "TradeOffer" => %w[cost-plus-delivery-offer.json food-delivery-offer.json],
    "TradeContract" => %w[cost-plus-contract.json exchange-child-contract.json],
    "TradeCommitment" => %w[food-customisation-commitment.json promotion-allocation.json],
    "TradePerformance" => %w[
      food-delivery-performance.json
      free-delivery-performance.json
      rto-performance.json
      standard-delivery-performance.json
    ],
    "TradeConsideration" => %w[
      additional-charges-breakup.json
      cost-plus-network-consideration.json
    ]
  }.freeze

  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
    @release = @root.join("releases/release2")
    @examples = @root.join("examples/release2/flows/trade/patterns/storefront/v1")
  end

  def test_migrated_objects_live_with_their_schema_pack_and_preserve_metadata
    MIGRATED_OBJECT_EXAMPLES.each do |pack, files|
      files.each do |file|
        path = @release.join("schema/extension/trade", pack, "v1/examples", file)
        example = JSON.parse(path.read)

        assert_equal(
          "https://schema.ion.id/release2/schema/extension/trade/#{pack}/v1/context.jsonld",
          example.fetch("@context"),
          path.to_s
        )
        assert_equal "ion:ION#{pack}", example.fetch("@type"), path.to_s
        assert_includes example.fetch("_comment"), "pack=#{pack}", path.to_s
        assert_includes example.fetch("_comment"), "Source metadata:", path.to_s
      end
    end
  end

  def test_storefront_return_and_substitution_are_individual_wire_messages
    expected_counts = { "return" => 5, "substitution" => 3 }

    expected_counts.each do |sequence, expected_count|
      files = Dir[@examples.join(sequence, "*.json")].sort
      assert_equal expected_count, files.length, sequence

      files.each do |file|
        message = JSON.parse(File.read(file))
        assert message.key?("context"), file
        assert message.key?("message"), file
        refute message.key?("messages"), file
        refute message.key?("fragments"), file
      end
    end
  end

  def test_non_wire_branch_vectors_live_with_tooling
    fixture = @root.join("tools/trade/fixtures/r2-branch-cases.json")
    data = JSON.parse(fixture.read)

    assert data.key?("cases")
    refute data.key?("context")
    refute data.key?("message")
  end

  def test_old_mixed_example_directories_are_absent
    refute @release.join("flows/trade/examples/r2-candidate").exist?
    refute @release.join("flows/trade/examples/r2-lifecycle").exist?
    refute @release.join("flows/trade/patterns/storefront/v1/examples").exist?
  end
end
