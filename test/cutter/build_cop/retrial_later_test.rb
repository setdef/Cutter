# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "cutter/github/error"

class BuildCopRetrialLaterTest < RetrialTestCase
  def initialize(name)
    super
    failed_once
    never_tried
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Error, "GitHub answered 502" }
  end

  def test_still_runs_the_failed_jobs_again_when_github_fails_to_start_the_try
    assert_equal [STARTED.first, FakeCI::Rerun.new(2)], taken
  end

  def test_warns_that_a_later_run_tries_again
    problem = decision.take(live)

    assert_equal ["GitHub answered 502; a later run of the build cop tries the commit before again", false],
                 [problem.to_s, problem.left?]
  end
end
