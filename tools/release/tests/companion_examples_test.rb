require "json"
require "minitest/autorun"
require "pathname"
require "yaml"

class SharedFlowExamplesTest < Minitest::Test
  def setup
    @root = Pathname.new(__dir__).join("../../..").expand_path
    @flows = @root.join("flows")
  end

  def test_shared_flow_payloads_are_complete_action_envelopes
    files = Dir[@flows.join("**/examples/**/*.json")].sort +
      Dir[@flows.join("core/**/*.json")].sort

    assert_equal 104, files.length

    files.each do |file|
      payload = JSON.parse(File.read(file))

      assert_kind_of Hash, payload, file
      assert payload.key?("context"), file
      assert payload.key?("message") || payload.key?("error"), file
    end
  end

  def test_reconciliation_layout_preserves_both_initiator_sequences
    root = @flows.join("core/api/v2.0.0/reconcilliation")

    assert root.join("README.md").file?
    assert root.join("reconcile-request.json").file?
    assert root.join("on-reconcile-response.json").file?
    assert_equal 3, Dir[root.join("bap-initiated/*.json")].length
    assert_equal 3, Dir[root.join("bpp-initiated/*.json")].length
  end

  def test_cancellation_variant_references_shared_flow_payloads
    variant_path = @root.join(
      "flows/trade/variants/cancellation/v1/variant.yaml"
    )
    variant = YAML.safe_load(variant_path.read, aliases: true)
    references = variant.fetch("examples").values.flatten

    assert_equal 8, references.length
    references.each do |reference|
      assert @root.join(reference).file?, reference
    end
  end

  def test_payloads_are_absent_from_release_specific_trees
    release = @root.join("releases/release2")

    assert_empty Dir[release.join("flows/**/examples")]
    refute release.join("schema/core/api/v2.0.0/examples").exist?
    refute @root.join("examples").exist?
  end
end
