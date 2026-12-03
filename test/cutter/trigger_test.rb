# frozen_string_literal: true

require "test_helper"
require "support/trigger_test_case"

class TriggerTest < TriggerTestCase
  def test_runs_for_a_branch_of_fixes_to_one_minor_version
    assert_equal [nil, nil, nil], notices(%w[release/1.0 release/0.4 release/12.30])
  end

  def test_previews_nothing_for_a_branch_whose_name_goes_past_the_two_numbers
    names = ["release/1.0.1", "release/1.0-fix", "release/1.0/next", "release/1.0\nrelease/1.1", "xrelease/1.0",
             "release/1", "release/1.", "release/.1", "release/1.x"]

    assert_equal names, unpreviewed(names)
  end

  def test_previews_nothing_for_a_branch_whose_numbers_have_a_leading_zero
    names = %w[release/01.0 release/1.00]

    assert_equal names, unpreviewed(names)
  end

  def test_runs_for_a_projects_release_branch_when_packages_are_given
    assert_equal [nil], notices(%w[release/1.0], PACKAGES)
  end

  def test_previews_nothing_for_a_package_branch_when_no_packages_are_given
    assert_equal "Cutter previews nothing for the branch invoice/release/1.0, since it previews only trunk " \
                 "or a release/X.Y branch.",
                 notices(%w[invoice/release/1.0]).first
  end

  def test_does_not_refuse_a_branch_it_previews_nothing_on
    assert_nil trigger("feature/csv").refusal
  end

  def test_has_no_notice_for_a_tag
    assert_nil trigger("v0.4.0", "GITHUB_REF_TYPE" => "tag").notice
  end

  def test_refuses_any_other_event_before_looking_at_the_branch
    assert_equal "this workflow runs for a branch or a tag, not for pull_request",
                 trigger("feature/csv", "GITHUB_EVENT_NAME" => "pull_request").refusal
  end

  def test_refuses_a_packages_input_it_can_not_read_for_a_branch_it_previews_nothing_on
    assert_equal "the packages input's line invoice/ has no changelog path after its tag prefix",
                 trigger("feature/csv", {}, "invoice/\n").refusal
  end

  def test_refuses_a_tag_by_any_event_but_push
    assert_equal "v0.4.0 is released by a push of its tag, not by workflow_dispatch; " \
                 "push the tag, or rerun the run its push started",
                 trigger("v0.4.0", "GITHUB_REF_TYPE" => "tag", "GITHUB_EVENT_NAME" => "workflow_dispatch").refusal
  end
end
