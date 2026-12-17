require "base64"
require "json"
require "minitest/autorun"
require "open3"
require "yaml"

class UpdateContractHandshakeTest < Minitest::Test
  def setup
    @repository_root = File.expand_path("../../..", __dir__)
    @release = File.join(@repository_root, "releases/release2")
    @examples = File.join(
      @repository_root,
      "examples/release2/flows/trade/patterns/storefront/v1"
    )
    @core = load_yaml("schema/core/api/v2.0.0/ion-beckn.yaml")
  end

  def test_trade_contract_pack_has_no_obsolete_mutation_wrapper
    paths = %w[
      schema/extension/trade/TradeContract/v1/attributes.yaml
      schema/extension/trade/TradeContract/v1/schema.json
      schema/extension/trade/TradeContract/v1/context.jsonld
      schema/extension/trade/TradeContract/v1/vocab.jsonld
    ]

    paths.each do |path|
      refute_includes File.read(File.join(@release, path)), "change" + "Request", path
    end
  end

  def test_update_actions_carry_contract_and_callbacks_accept_both_signature_forms
    assert_equal ["contract"], @core.dig("components", "schemas", "UpdateAction", "required")
    assert_equal ["contract"], @core.dig("components", "schemas", "OnUpdateAction", "required")

    signature_refs = @core
      .dig("components", "parameters", "CallbackAuthorizationHeader", "schema", "oneOf")
      .map { |entry| entry.fetch("$ref") }

    assert_equal(
      ["#/components/schemas/CallbackSignature", "#/components/schemas/Signature"],
      signature_refs
    )
    assert_includes @core.dig("components", "schemas", "Context", "properties", "try", "description"),
      "PN may also originate"
  end

  def test_bpp_originated_substitution_uses_full_contract_preview_and_commit
    messages = load_sequence("substitution")

    assert_equal [["on_update", true], ["update", false], ["on_update", false]],
      messages.map { |entry| [entry.dig("context", "action"), entry.dig("context", "try")] }
    assert_equal messages[1].dig("context", "messageId"), messages[2].dig("context", "messageId")
    assert_equal messages[0].dig("message", "contract"), messages[1].dig("message", "contract")
    assert_equal messages[1].dig("message", "contract"), messages[2].dig("message", "contract")
    assert_equal wire_digest(messages[0]), messages[1].dig("context", "requestDigest", "digest")
  end

  def test_bap_originated_return_uses_preview_commit_and_later_state_update
    messages = load_sequence("return")

    assert_equal(
      [["update", true], ["on_update", true], ["update", false], ["on_update", false], ["on_update", false]],
      messages.map { |entry| [entry.dig("context", "action"), entry.dig("context", "try")] }
    )
    assert_equal messages[0].dig("context", "messageId"), messages[1].dig("context", "messageId")
    assert_equal messages[2].dig("context", "messageId"), messages[3].dig("context", "messageId")
    assert_equal messages[1].dig("message", "contract"), messages[2].dig("message", "contract")
    assert_equal messages[2].dig("message", "contract"), messages[3].dig("message", "contract")
    assert_equal wire_digest(messages[1]), messages[2].dig("context", "requestDigest", "digest")
  end

  private

  def load_yaml(path)
    YAML.safe_load(File.read(File.join(@release, path)), aliases: true)
  end

  def load_json(path)
    JSON.parse(File.read(File.join(@release, path)))
  end

  def load_sequence(path)
    Dir[File.join(@examples, path, "*.json")].sort.map do |file|
      JSON.parse(File.read(file))
    end
  end

  def wire_digest(message)
    bytes = JSON.generate(message)
    digest, error, status = Open3.capture3("openssl", "dgst", "-blake2b512", "-binary", stdin_data: bytes)
    assert status.success?, "openssl BLAKE2b-512 failed: #{error}"
    "BLAKE-512=#{Base64.strict_encode64(digest)}"
  end
end
