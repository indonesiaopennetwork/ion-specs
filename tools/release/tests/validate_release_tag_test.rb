#!/usr/bin/env ruby

require "fileutils"
require "minitest/autorun"
require "open3"
require "tmpdir"
require_relative "../validate_release_tag"

class ValidateReleaseTagTest < Minitest::Test
  def test_accepts_matching_annotated_tag
    with_repository do |root, release, commit|
      git(root, "tag", "-a", "release2", "-m", "ION spec Release 2", commit)

      assert_empty IonReleaseTag.validate(
        release,
        repository_root: root,
        expected_commit: commit
      )
    end
  end

  def test_rejects_lightweight_tag
    with_repository do |root, release, commit|
      git(root, "tag", "release2", commit)

      errors = IonReleaseTag.validate(release, repository_root: root)

      assert_includes errors, "release tag must be annotated: release2"
    end
  end

  def test_rejects_wrong_publication_commit
    with_repository do |root, release, commit|
      git(root, "tag", "-a", "release2", "-m", "ION spec Release 2", commit)

      errors = IonReleaseTag.validate(
        release,
        repository_root: root,
        expected_commit: "f" * 40
      )

      assert errors.any? { |error| error.include?("expected #{'f' * 40}") }
    end
  end

  private

  def with_repository
    Dir.mktmpdir do |root|
      git(root, "init", "-q")
      git(root, "config", "user.email", "spec@example.com")
      git(root, "config", "user.name", "Spec Test")
      release = File.join(root, "releases", "release2")
      FileUtils.mkdir_p(release)
      File.write(
        File.join(release, "release.yaml"),
        "name: release2\nstatus: published\n"
      )
      git(root, "add", ".")
      git(root, "commit", "-q", "-m", "Publish Release 2")
      commit = git(root, "rev-parse", "HEAD")
      yield root, release, commit
    end
  end

  def git(root, *arguments)
    stdout, stderr, status = Open3.capture3("git", *arguments, chdir: root)
    raise stderr unless status.success?

    stdout.strip
  end
end
