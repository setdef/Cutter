# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "support/refused_try"

class BuildCopRetrialRefusedTest < RetrialTestCase
  include RefusedTry

  NOTE = "The commit before it, #{PASSED.short}, wasn't tried again, so the failure may have begun outside the " \
         "repository.".freeze

  def initialize(name)
    super
    never_tried
  end

  def test_tries_the_commit_before_and_runs_the_commit_again_when_nothing_has_tried_it
    assert_equal [["rerun", "", "2"], [*STARTED, FakeCI::Rerun.new(2)]], [outputs, taken]
  end

  def test_reverts_when_github_refuses_the_branch
    refuse(:create_branch)

    assert_equal [[FakeCI::Started.new("ci.yml", "trunk")], ["revert", BROKE.sha, "2"]], [taken, outputs]
  end

  def test_leaves_nothing_for_a_person_when_the_revert_lands
    refuse(:create_branch)

    assert_nil decision.take(live)
  end

  def test_says_in_the_reverts_message_that_the_commit_before_wasnt_tried_again
    refuse(:create_branch)
    taken

    assert_equal "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n\n#{NOTE}\n\nFailed jobs, in " \
                 "#{PAGE}/2:\n\n- test\n", clones.events.first.last
  end

  def test_says_it_reverts_untried_and_leaves_nothing_pending
    refuse(:create_branch)
    taken

    assert_equal ["though the commit before it, #{PASSED.short}, wasn't tried again", false],
                 [decision.summary[/though .*? again/], decision.pending?]
  end
end
