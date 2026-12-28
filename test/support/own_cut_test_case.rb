# frozen_string_literal: true

require "support/cut_test_case"

class OwnCutTestCase < CutTestCase
  # A run whose release has no artifact, so that no download step ran, with
  # the version workflow's record, and none of a cut.
  NOTHING_DOWNLOADED = { "CUTTER_ARTIFACT" => "", "CUTTER_ARTIFACT_PATH" => "/no/such/folder" }.freeze
  # The release job makes the commit only for a project that says so.
  UNTESTED = "tag-tested-commits-only: false\n#{SETTINGS}".freeze
  FILES = CutTestCase::FILES.merge(".config/cutter.yml" => UNTESTED).freeze
  # What the version commit on the branch is made of, when there is one.
  ON_BRANCH = ["chore: write v0.4.0 into the version files"].freeze

  private

  def run_own(overrides = {}, record: {})
    hold_cut
    run_untagged({ **NOTHING_DOWNLOADED, **overrides }, record:)
  end

  def assert_wrote_on_the_branch
    assert_equal [ON_BRANCH, [], []], [checkout.pushed.map(&:message), github.cut, github.created]
  end

  def assert_cut_nothing
    assert_equal [[], [], []], [github.cut, github.created, checkout.pushed]
  end
end
