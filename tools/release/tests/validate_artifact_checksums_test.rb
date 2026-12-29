#!/usr/bin/env ruby

require "digest"
require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../validate_artifact_checksums"

class ValidateArtifactChecksumsTest < Minitest::Test
  def test_complete_release_inventory_passes
    with_release do |root, manifest|
      assert_empty IonArtifactChecksums.validate(root, manifest)
    end
  end

  def test_modified_artifact_is_rejected
    with_release do |root, manifest|
      File.write(File.join(root, "schema/vendored/dependency.yaml"), "changed")
      errors = IonArtifactChecksums.validate(root, manifest)
      assert errors.any? { |error| error.include?("checksum mismatch") }
    end
  end

  def test_unrecorded_release_file_is_rejected
    with_release do |root, manifest|
      File.write(File.join(root, "schema/vendored/unrecorded.yaml"), "extra")
      errors = IonArtifactChecksums.validate(root, manifest)
      assert_includes errors, "release artifact is not checksummed: schema/vendored/unrecorded.yaml"
    end
  end

  def test_unrecorded_ion_owned_file_is_allowed_in_draft
    with_release do |root, manifest|
      FileUtils.mkdir_p(File.join(root, "flows/trade"))
      File.write(File.join(root, "flows/trade/pattern.yaml"), "id: storefront\n")
      assert_empty IonArtifactChecksums.validate(root, manifest)
    end
  end

  def test_draft_rejects_checksum_for_ion_owned_file
    with_release do |root, manifest|
      relative = "flows/trade/pattern.yaml"
      FileUtils.mkdir_p(File.dirname(File.join(root, relative)))
      File.write(File.join(root, relative), "id: storefront\n")
      manifest["artifactChecksums"][relative] = Digest::SHA256.hexdigest("id: storefront\n")

      errors = IonArtifactChecksums.validate(root, manifest)
      assert_includes errors, "draft checksum records ION-authored artifact: flows/trade/pattern.yaml"
    end
  end

  def test_unrecorded_ion_owned_file_is_rejected_after_publication
    with_release(status: "published") do |root, manifest|
      FileUtils.mkdir_p(File.join(root, "flows/trade"))
      File.write(File.join(root, "flows/trade/pattern.yaml"), "id: storefront\n")
      errors = IonArtifactChecksums.validate(root, manifest)
      assert_includes errors, "release artifact is not checksummed: flows/trade/pattern.yaml"
    end
  end

  def test_recorded_ion_owned_file_passes_after_publication
    with_release(status: "published") do |root, manifest|
      relative = "flows/trade/pattern.yaml"
      FileUtils.mkdir_p(File.dirname(File.join(root, relative)))
      File.write(File.join(root, relative), "id: storefront\n")
      manifest["artifactChecksums"][relative] = Digest::SHA256.hexdigest("id: storefront\n")

      assert_empty IonArtifactChecksums.validate(root, manifest)
    end
  end

  def test_version_1_uses_original_artifact_roots
    with_release(schema_version: 1) do |_root, manifest|
      assert_equal %w[schema flows errors], IonArtifactChecksums.artifact_roots(manifest)
    end
  end

  def test_version_2_replaces_flows_and_errors_with_rules_in_published_inventory
    with_release(status: "published", schema_version: 2) do |root, manifest|
      assert_equal %w[schema rules], IonArtifactChecksums.artifact_roots(manifest)
      relative = "rules/rego/ion/release2/policy.rego"
      FileUtils.mkdir_p(File.dirname(File.join(root, relative)))
      File.write(File.join(root, relative), "package ion.release2\n")

      errors = IonArtifactChecksums.validate(root, manifest)

      assert_includes errors, "release artifact is not checksummed: rules/rego/ion/release2/policy.rego"
    end
  end

  def test_recorded_version_2_rule_passes_after_publication
    with_release(status: "published", schema_version: 2) do |root, manifest|
      relative = "rules/rego/ion/release2/policy.rego"
      body = "package ion.release2\n"
      FileUtils.mkdir_p(File.dirname(File.join(root, relative)))
      File.write(File.join(root, relative), body)
      manifest["artifactChecksums"][relative] = Digest::SHA256.hexdigest(body)

      assert_empty IonArtifactChecksums.validate(root, manifest)
    end
  end

  def test_os_metadata_is_not_a_release_artifact
    with_release do |root, manifest|
      File.write(File.join(root, "schema/.DS_Store"), "finder metadata")
      assert_empty IonArtifactChecksums.validate(root, manifest)
    end
  end

  def test_maintained_artifact_checksum_must_match_file
    Dir.mktmpdir do |root|
      relative = "schema/core/api/v2.0.0/ion-beckn.yaml"
      FileUtils.mkdir_p(File.dirname(File.join(root, relative)))
      File.write(File.join(root, relative), "maintained")
      manifest = {
        "status" => "draft",
        "artifactChecksums" => {},
        "dependencies" => [],
        "maintainedArtifacts" => [{
          "name" => "IONBecknProtocol",
          "path" => relative,
          "releasedSha256" => "0" * 64
        }]
      }

      errors = IonArtifactChecksums.validate(root, manifest)

      assert_includes errors, "maintained artifact released checksum mismatch: IONBecknProtocol"
    end
  end

  private

  def with_release(status: "draft", schema_version: 1)
    Dir.mktmpdir do |root|
      FileUtils.mkdir_p(File.join(root, "schema/vendored"))
      relative = "schema/vendored/dependency.yaml"
      File.write(File.join(root, relative), "content")
      checksum = Digest::SHA256.hexdigest("content")
      manifest = {
        "schemaVersion" => schema_version,
        "status" => status,
        "artifactChecksums" => { relative => checksum },
        "maintainedArtifacts" => [],
        "dependencies" => [{
          "name" => "dependency",
          "vendoredPath" => relative,
          "releasedSha256" => checksum
        }]
      }
      yield root, manifest
    end
  end
end
