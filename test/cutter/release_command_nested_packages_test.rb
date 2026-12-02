# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandNestedPackagesTest < CommandTestCase
  # Two packages whose tag prefixes start alike, `a/` and `a/b/`, each with a
  # release of its own.
  OUTER_RELEASED = "1a0b0c0#{'0' * 33}".freeze
  INNER_RELEASED = "2b0c0d0#{'0' * 33}".freeze
  PACKAGES = "a/ a/CHANGELOG.md\na/b/ a/b/CHANGELOG.md\n"
  ADDED = "## [Unreleased]\n\n### Added\n\n- `a` adds it.\n"

  def initialize(name)
    super
    files = { ["a/CHANGELOG.md", SHA] => ADDED, ["a/b/CHANGELOG.md", SHA] => ADDED }
    @github = FakeGitHub.new(trunk: [OUTER_RELEASED, INNER_RELEASED, SHA], jobs: PASSED, files:,
                             releases: %w[a/v0.1.0 a/b/v5.0.0],
                             tags: { "a/v0.1.0" => OUTER_RELEASED, "a/b/v5.0.0" => INNER_RELEASED })
  end

  def test_follows_the_outer_package_release_before_it_alone
    run_with("GITHUB_REF_NAME" => "a/v0.1.1")

    assert_equal "commit=#{SHA}\nversion=0.1.1\ntag=a/v0.1.1\npublished=true\nrecord=true\n", outputs
  end

  def test_leaves_the_inner_packages_version_out_of_the_outer_packages
    run_with("GITHUB_REF_NAME" => "a/v5.1.0")

    assert_equal "a/CHANGELOG.md at 4f2a9c1 calls for a/v0.1.1, not a/v5.1.0\n", summary
  end

  def test_follows_the_inner_package_release_before_it_alone
    run_with("GITHUB_REF_NAME" => "a/b/v5.1.0")

    assert_equal "commit=#{SHA}\nversion=5.1.0\ntag=a/b/v5.1.0\npublished=true\nrecord=true\n", outputs
  end

  def test_leaves_a_tag_that_only_looks_inner_to_the_outer_package
    run_with("GITHUB_REF_NAME" => "a/bv1.0.0")

    assert_equal "a/bv1.0.0 is not a/v plus a version such as a/v0.4.0\n", summary
  end

  private

  def run_with(overrides = {}) = super({ "CUTTER_PACKAGES" => PACKAGES }.merge(overrides))
end
