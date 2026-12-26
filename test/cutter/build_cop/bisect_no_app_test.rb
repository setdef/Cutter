# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/refused_try"

class BuildCopBisectNoAppTest < BisectTestCase
  # A batch with a commit that changes a workflow file, for a build cop with
  # no App.
  include RefusedTry

  def initialize(name)
    super
    hold(files: { THIRD.sha => [".github/workflows/ci.yml"] })
  end

  def test_bisects_with_the_runs_token_where_github_takes_the_branch
    assert_equal [FakeCI::Created, FakeCI::Started], taken.map(&:class)
  end

  def test_says_what_it_does_when_github_refuses_the_branch
    assert_includes decision.summary, " #{THIRD.short} changes .github/workflows/ci.yml, so GitHub may refuse the " \
                                      "run's token that branch, and the build cop then leaves the commits to a person."
  end

  def test_leaves_a_refusal_with_another_status_to_the_callers_setup
    refuse(:create_branch)

    assert_raises(Cutter::GitHub::Rejected) { decision.take(live) }
  end
end
