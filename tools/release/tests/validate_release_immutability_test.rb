#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "../validate_release_immutability"

class ValidateReleaseImmutabilityTest < Minitest::Test
  def test_only_published_releases_are_protected
    Dir.mktmpdir do |root|
      write_manifest(root, "release1", "published")
      write_manifest(root, "release2", "draft")
      assert_equal ["releases/release1"], IonReleaseImmutability.published_release_paths(File.join(root, "releases"))
    end
  end

  def test_changes_under_published_release_are_rejected
    errors = IonReleaseImmutability.validate(
      ["releases/release1"],
      ["README.md", "releases/release1/schema/common/Address/v1/attributes.yaml"]
    )
    assert_equal 1, errors.length
    assert_includes errors.first, "published release is immutable"
  end

  def test_rule_changes_under_published_version_2_release_are_rejected
    errors = IonReleaseImmutability.validate(
      ["releases/release2"],
      ["releases/release2/rules/rego/ion/release2/policy.rego"]
    )

    assert_equal 1, errors.length
    assert_includes errors.first, "published release is immutable"
  end

  def test_existing_draft_may_transition_to_published
    errors = IonReleaseImmutability.validate_transitions(
      { "releases/release1" => "draft" },
      { "releases/release1" => "published" }
    )

    assert_empty errors
  end

  def test_published_release_may_not_return_to_draft_without_retraction
    errors = IonReleaseImmutability.validate_transitions(
      { "releases/release2" => "published" },
      { "releases/release2" => "draft" }
    )

    assert_equal ["published release may return to draft only through an authorized retraction: releases/release2"], errors
  end

  def test_authorized_retraction_allows_published_release_to_return_to_draft
    errors = IonReleaseImmutability.validate_transitions(
      { "releases/release2" => "published" },
      { "releases/release2" => "draft" },
      authorized_retractions: ["releases/release2"]
    )

    assert_empty errors
  end

  def test_retraction_ledger_authorizes_exact_transition
    Dir.mktmpdir do |root|
      releases_root = File.join(root, "releases")
      FileUtils.mkdir_p(releases_root)
      File.write(
        File.join(releases_root, "publication-retractions.yaml"),
        <<~YAML
          schemaVersion: 1
          retractions:
          - release: release2
            publicationCommit: 0f62379f09c3a44229dd9a53a243a39fe40933b0
            publishedAt: '2026-12-21T15:17:29Z'
            retractedAt: '2026-12-23T05:22:19Z'
            reason: Publication was retracted before announcement.
            announcementMade: false
        YAML
      )

      authorized, errors = IonReleaseImmutability.authorized_retractions(
        releases_root,
        { "releases/release2" => "published" },
        { "releases/release2" => "draft" }
      )

      assert_empty errors
      assert_equal ["releases/release2"], authorized
    end
  end

  def test_historical_retraction_ledger_does_not_require_another_transition
    Dir.mktmpdir do |root|
      releases_root = File.join(root, "releases")
      FileUtils.mkdir_p(releases_root)
      File.write(
        File.join(releases_root, "publication-retractions.yaml"),
        <<~YAML
          schemaVersion: 1
          retractions:
          - release: release2
            publicationCommit: 0f62379f09c3a44229dd9a53a243a39fe40933b0
            publishedAt: '2026-12-21T15:17:29Z'
            retractedAt: '2026-12-23T05:22:19Z'
            reason: Publication was retracted before announcement.
            announcementMade: false
        YAML
      )

      authorized, errors = IonReleaseImmutability.authorized_retractions(
        releases_root,
        { "releases/release2" => "draft" },
        { "releases/release2" => "draft" }
      )

      assert_empty errors
      assert_empty authorized
    end
  end

  def test_new_release_may_not_appear_as_published
    errors = IonReleaseImmutability.validate_transitions(
      {},
      { "releases/release1" => "published" }
    )

    assert_equal ["published release must transition from an existing draft: releases/release1"], errors
  end

  private

  def write_manifest(root, name, status)
    directory = File.join(root, "releases", name)
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "release.yaml"), "status: #{status}\n")
  end
end
