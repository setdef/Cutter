# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandBranchNoticeTest < CommandTestCase
  OTHER_BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "release/next" }.freeze
  DISPATCH = OTHER_BRANCH.merge("GITHUB_EVENT_NAME" => "workflow_dispatch").freeze
  MESSAGE = "Cutter previews nothing for the branch release/next, since it previews only trunk " \
            "or a release/X.Y branch."

  def test_passes_a_run_for_a_branch_it_does_not_release_from_and_asks_for_the_settings_file_and_the_mainline_branch
    assert_equal [0, %i[file branch_commit]], [run_with(OTHER_BRANCH), github.requests]
  end

  def test_says_in_a_notice_and_the_summary_that_it_previews_nothing_on_the_branch_and_why
    run_with(OTHER_BRANCH)

    assert_equal ["::notice::#{MESSAGE}\n", "#{MESSAGE}\n"], [annotations, summary]
  end

  def test_sets_no_commit_version_or_tag_for_a_branch_it_previews_nothing_on
    run_with(OTHER_BRANCH)

    assert_equal "published=false\nrecord=false\n", outputs
  end

  def test_passes_a_dispatch_on_a_branch_it_does_not_release_from
    assert_equal [0, %i[file branch_commit]], [run_with(DISPATCH), github.requests]
  end

  def test_checks_the_packages_input_before_the_branch
    status = run_with(OTHER_BRANCH.merge("CUTTER_PACKAGES" => "invoice/\n"))

    assert_equal [1, "the packages input's line invoice/ has no changelog path after its tag prefix\n"],
                 [status, summary]
  end

  def test_names_each_packages_release_branch_in_the_notice_when_the_input_has_packages
    run_with(OTHER_BRANCH.merge("CUTTER_PACKAGES" => "invoice/ gems/invoice/CHANGELOG.md\n"))

    assert_equal "Cutter previews nothing for the branch release/next, since it previews only trunk, " \
                 "a release/X.Y branch, or invoice/release/X.Y.\n",
                 summary
  end
end
