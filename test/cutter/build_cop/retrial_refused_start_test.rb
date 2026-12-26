# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "support/refused_try"

class BuildCopRetrialRefusedStartTest < RetrialTestCase
  include RefusedTry

  def initialize(name)
    super
    never_tried
  end

  def test_deletes_the_branch_and_reverts_when_github_refuses_to_start_the_workflow_there
    refuse(:start_workflow) { it == BRANCH }

    assert_equal [STARTED.first, FakeCI::Deleted.new(BRANCH), FakeCI::Started.new("ci.yml", "trunk")], taken
  end

  def test_only_reruns_after_a_first_failure_when_github_refuses_the_branch
    failed_once
    refuse(:create_branch)

    assert_equal [nil, [FakeCI::Rerun.new(2)]], [decision.take(live), github.changes]
  end
end
