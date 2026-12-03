# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/workflows"
require "cutter/github/error"

class BuildCopLiveStartRejectedTest < BuildCopTestCase
  SAME = "a later run gets the same answer until you put your setup right"
  REJECTED = Cutter::GitHub::Rejected.new("GitHub answered 422", status: 422)
  FAILED = Cutter::GitHub::Error.new("GitHub answered 502", status: 502)

  def test_stays_for_a_person_when_github_rejects_the_start_of_ci_after_the_push
    refuse("ci.yml" => REJECTED)

    assert_equal "GitHub answered 422; ci.yml did not start on trunk; #{SAME}", decision.take(live).to_s
  end

  def test_starts_the_workflow_after_the_one_github_rejected
    refuse("ci.yml" => REJECTED)
    decision.take(live)

    assert_equal [FakeCI::Started.new("per-push.yml", "trunk")], github.changes
  end

  def test_stays_for_a_person_when_one_start_is_rejected_and_the_other_failed_on_github
    refuse("ci.yml" => FAILED, "per-push.yml" => REJECTED)

    assert_equal "GitHub answered 502; ci.yml did not start on trunk; GitHub answered 422; per-push.yml did not " \
                 "start on trunk; #{SAME}", decision.take(live).to_s
  end

  private

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", "per-push.yml"), :app)

  def refuse(errors)
    fake = github
    github.define_singleton_method(:start_workflow) do |workflow, branch|
      raise errors.fetch(workflow) if errors.key?(workflow)

      fake.requests << FakeCI::Started.new(workflow, branch)
    end
  end
end
