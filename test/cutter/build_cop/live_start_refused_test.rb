# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/workflows"
require "cutter/github/error"

class BuildCopLiveStartRefusedTest < BuildCopTestCase
  AFTER = "the revert is on trunk, and the next CI run there tests it"

  def test_says_what_is_left_when_github_refuses_to_start_ci_after_the_push
    refuse("ci.yml")

    assert_equal "GitHub answered 422; ci.yml did not start on trunk; #{AFTER}", decision.take(live).to_s
  end

  def test_starts_the_workflow_after_the_one_github_refused
    refuse("ci.yml")
    decision.take(live)

    assert_equal [FakeCI::Started.new("per-push.yml", "trunk")], github.changes
  end

  def test_says_each_workflow_github_refused
    refuse("ci.yml", "per-push.yml")

    assert_equal "GitHub answered 422; ci.yml did not start on trunk; GitHub answered 422; per-push.yml did not " \
                 "start on trunk; #{AFTER}", decision.take(live).to_s
  end

  private

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", "per-push.yml"), :app)

  def refuse(*workflows)
    # GitHub refuses each of the workflows, and the stand-in records the rest.
    fake = github
    github.define_singleton_method(:start_workflow) do |workflow, branch|
      raise Cutter::GitHub::Error, "GitHub answered 422" if workflows.include?(workflow)

      fake.requests << FakeCI::Started.new(workflow, branch)
    end
  end
end
