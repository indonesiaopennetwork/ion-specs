#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../generate_error_registry"

class GenerateErrorRegistryTest < Minitest::Test
  def write_shared_fixture(root, beckn_codes: ["CTX_MISSING_FIELD"])
    FileUtils.mkdir_p(File.join(root, "errors"))
    FileUtils.mkdir_p(File.join(root, "releases", "release2", "schema", "core", "api", "v2.0.0"))
    File.write(File.join(root, "errors", "beckn.yaml"), <<~YAML)
      protocol: beckn
      protocol_version: 2.0.0
      scope: protocol
      source_ref: https://schema.ion.id/release2/schema/core/api/v2.0.0/ion-beckn.yaml#/components/schemas/ErrorCode
      usage:
        errorCode: Canonical top-level code.
        detailsCause: Underlying sector or downstream code.
      errors:
      #{beckn_codes.map { |code| "- {code: #{code}, layer: context, title: Test error, description: Test description.}" }.join("\n")}
    YAML
    File.write(
      File.join(root, "releases", "release2", "schema", "core", "api", "v2.0.0", "ion-beckn.yaml"),
      {"components" => {"schemas" => {"ErrorCode" => {"enum" => beckn_codes}}}}.to_yaml
    )
  end

  def test_builds_shared_error_registry
    Dir.mktmpdir do |root|
      write_shared_fixture(root)
      File.write(File.join(root, "errors", "trade.yaml"), <<~YAML)
        - code: ION-A2001
          sector: trade
          title: { en: Invalid resource }
      YAML
      File.write(File.join(root, "errors", "logistics.yaml"), <<~YAML)
        - code: ION-B5001
          sector: logistics
          title: { en: Delivery attempt limit reached }
      YAML

      error, = IonReleaseErrorRegistry.build(root)
      assert_empty error[2]
      assert_equal 2, error[1]["count"]
      assert_equal({"trade" => 1, "logistics" => 1}, error[1]["bySector"])
      assert_equal ["ION-A2001", "ION-B5001"], error[1]["errors"].map { |entry| entry["code"] }
      assert_equal 1, error[1]["protocolErrorCount"]
      assert_equal ["CTX_MISSING_FIELD"], error[1]["protocolErrors"].map { |entry| entry["code"] }
      assert_equal "beckn", error[1].dig("protocol", "protocol")
      assert_equal "2.1.0", error[1]["version"]
      assert_equal "Do not edit directly. Run tools/release/generate_error_registry.rb --write.", error[1]["_generated"]
    end
  end

  def test_rejects_sector_code_mismatch
    Dir.mktmpdir do |root|
      write_shared_fixture(root)
      File.write(File.join(root, "errors", "trade.yaml"), "- {code: ION-B2001, sector: trade}\n")
      File.write(File.join(root, "errors", "logistics.yaml"), "- {code: ION-B5001, sector: logistics}\n")

      error, = IonReleaseErrorRegistry.build(root)
      assert_includes error[2], "invalid Trade error code: ION-B2001"
    end
  end

  def test_requires_beckn_catalogue_to_match_error_code_enum
    Dir.mktmpdir do |root|
      write_shared_fixture(root, beckn_codes: ["CTX_MISSING_FIELD", "CTX_INVALID_FIELD"])
      File.write(File.join(root, "errors", "beckn.yaml"), <<~YAML)
        protocol: beckn
        source_ref: https://schema.ion.id/release2/schema/core/api/v2.0.0/ion-beckn.yaml#/components/schemas/ErrorCode
        errors:
        - {code: CTX_MISSING_FIELD, layer: context, title: Missing field, description: A field is missing.}
      YAML
      File.write(File.join(root, "errors", "trade.yaml"), "[]\n")
      File.write(File.join(root, "errors", "logistics.yaml"), "[]\n")

      error, = IonReleaseErrorRegistry.build(root)
      assert_includes error[2], "errors/beckn.yaml: ErrorCode enum code is not catalogued: CTX_INVALID_FIELD"
      assert_includes error[2], "errors/beckn.yaml: codes must follow ErrorCode enum order"
    end
  end

  def test_rejects_beckn_code_not_in_error_code_enum
    Dir.mktmpdir do |root|
      write_shared_fixture(root)
      File.write(File.join(root, "errors", "beckn.yaml"), <<~YAML)
        protocol: beckn
        source_ref: https://schema.ion.id/release2/schema/core/api/v2.0.0/ion-beckn.yaml#/components/schemas/ErrorCode
        errors:
        - {code: CTX_MISSING_FIELD, layer: context, title: Missing field, description: A field is missing.}
        - {code: CTX_NOT_CANONICAL, layer: context, title: Noncanonical, description: Not canonical.}
      YAML
      File.write(File.join(root, "errors", "trade.yaml"), "[]\n")
      File.write(File.join(root, "errors", "logistics.yaml"), "[]\n")

      error, = IonReleaseErrorRegistry.build(root)
      assert_includes error[2], "errors/beckn.yaml: code is not in the ErrorCode enum: CTX_NOT_CANONICAL"
    end
  end

  def test_rejects_unknown_sector_protocol_code
    Dir.mktmpdir do |root|
      write_shared_fixture(root)
      File.write(
        File.join(root, "errors", "trade.yaml"),
        "- {code: ION-A2001, sector: trade, protocol_code: BIZ_NOT_CANONICAL}\n"
      )
      File.write(File.join(root, "errors", "logistics.yaml"), "[]\n")

      error, = IonReleaseErrorRegistry.build(root)
      assert_includes(
        error[2],
        "ION-A2001: protocol_code is not in the Beckn ErrorCode catalogue: BIZ_NOT_CANONICAL"
      )
    end
  end

  def test_requires_beckn_title_and_description
    Dir.mktmpdir do |root|
      write_shared_fixture(root)
      File.write(File.join(root, "errors", "beckn.yaml"), <<~YAML)
        protocol: beckn
        source_ref: https://schema.ion.id/release2/schema/core/api/v2.0.0/ion-beckn.yaml#/components/schemas/ErrorCode
        errors:
        - {code: CTX_MISSING_FIELD, layer: context}
      YAML
      File.write(File.join(root, "errors", "trade.yaml"), "[]\n")
      File.write(File.join(root, "errors", "logistics.yaml"), "[]\n")

      error, = IonReleaseErrorRegistry.build(root)
      assert_includes error[2], "CTX_MISSING_FIELD: title must be a non-empty string"
      assert_includes error[2], "CTX_MISSING_FIELD: description must be a non-empty string"
    end
  end
end
