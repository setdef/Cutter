# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandTrialTest < CutRunTestCase
  # A trial of the build cop's at 4f2a9c1.
  TRIAL = "bisect/#{SHA}".freeze

  def test_cuts_the_version_that_a_release_of_the_commit_would_have
    cut(TRIAL)

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end

  def test_cuts_the_next_patch_when_the_commit_has_nothing_to_release
    hold({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })
    cut(TRIAL)

    assert_equal [["v0.3.3", ruby("0.3.3")]], [[ran.outputs.fetch("tag"), written.dig(0, 1, GEM, 1)]]
  end

  def test_cuts_a_first_version_in_a_project_with_no_release
    hold({ "CHANGELOG.md" => "## [Unreleased]\n", GEM => ruby("0.0.0") }, tags: {})
    cut(TRIAL)

    assert_equal "0.1.0", ran.outputs.fetch("version")
  end

  def test_builds_the_commit_as_it_is_when_a_version_cant_be_written
    hold({ GEM => ruby("1.0.0") })
    cut(TRIAL)

    assert_equal [[], SHA, ""], [written, *ran.outputs.values_at("commit", "version")]
    assert_equal "Build 4f2a9c1 as it is.\n", ran.summary
  end
end
