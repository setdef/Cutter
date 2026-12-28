# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"

class CutPrereleaseTest < CutTestCase
  # The changelog calls for a new major version after v1.4.0, and so for its
  # first pre-release.
  FILES = CutTestCase::FILES.merge(
    ".config/cutter.yml" => "breaking: pre-release\n#{SETTINGS}",
    "CHANGELOG.md" => "## [Unreleased]\n\n### Changed\n\n- **Breaking:** `invoice total` rounds to cents.\n"
  ).freeze

  def initialize(name)
    super
    made_as("chore: write v2.0.0-beta.1 into the version files", SHA)
    writes(GEM => version("2.0.0.pre.beta.1"))
  end

  def test_releases_a_pre_release_from_the_cut_commit
    run_prerelease

    assert_equal([["v2.0.0-beta.1", CUT]], github.created.map { [it.tag, it.commit] })
  end

  def test_has_the_record_step_bring_its_version_to_the_branch
    run_prerelease

    assert_includes outputs, "record=true\n"
    assert_includes outputs, "record-tag=v2.0.0-beta.1\nrecord-commit=#{CUT}\n"
  end

  private

  def run_prerelease
    cut(tags: { "v1.4.0" => InvoiceRepository::RELEASED }, releases: ["v1.4.0"], changed: { SHA => ["CHANGELOG.md"] })
    run_cut(tags: ["v2.0.0-beta.1"])
  end
end
