# frozen_string_literal: true

require "test_helper"
require "support/ran_workflow"
require "support/version_per_push_test_case"

class VersionCommitPerPushStaleTest < VersionPerPushTestCase
  def initialize(name)
    super
    tip({ GEM => version("0.4.0") })
  end

  def test_starts_both_on_a_tip_that_states_the_version_and_has_no_run
    run_untagged

    assert_equal BOTH, started
  end

  def test_starts_ci_alone_on_a_tip_that_has_a_per_push_run
    ran("per-push.yml")

    assert_equal BOTH.take(1), started
  end

  def test_starts_neither_on_a_tip_that_has_a_ci_run
    ran("ci.yml")

    assert_empty started
  end

  private

  def ran(workflow)
    @github = RanWorkflow.on(FakeGitHub, workflow, **HELD, jobs: PASSED, files: FILES)
    run_untagged
  end
end
