# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitAppIssueTest < VersionCommitTestCase
  TRIED = "A run for a branch tried to push a version commit, which writes the version it would release into the " \
          "files that the version-files setting declares, and GitHub refuses the run's token a push to a branch " \
          "whose workflow files differ from those on the default branch."

  def test_says_that_cutter_tried_to_push_a_version_commit
    declare(version("0.3.2"), differing: true, app: nil)
    run_untagged({ "CUTTER_DEFAULT_BRANCH" => "stable", "CUTTER_ISSUES" => "true" })
    body = tracker.changes.grep(FakeTracker::Filed).fetch(0).body

    assert_equal TRIED, body[/\*\*What Cutter tried\*\*\n\n(.*?)\n\n/m, 1]
  end
end
