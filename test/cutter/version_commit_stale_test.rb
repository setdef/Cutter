# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "cutter/seen_run"
require "support/version_commit_test_case"

class VersionCommitStaleTest < VersionCommitTestCase
  TIP = "c0ffee0#{'0' * 33}".freeze

  class Undispatchable < FakeGitHub
    def start_workflow(*) = raise(Cutter::GitHub::Error, "GitHub answered 503")
  end

  def self.run_for(event)
    Cutter::SeenRun.new(id: 7, event:, status: "queued", url: "https://github.com/run/7")
  end

  def test_starts_the_workflow_on_a_tip_that_states_the_version_and_has_no_run
    tip({ GEM => version("0.4.0") })
    run_untagged

    assert_equal [[], [["ci.yml", "trunk"]]], [written, started]
  end

  def test_says_that_it_started_the_workflow_on_the_tip
    tip({ GEM => version("0.4.0") })
    run_untagged

    assert_includes annotations, "::notice::the version files at 4f2a9c1 don't all state 0.4.0: " \
                                 "lib/invoice/version.rb states 0.3.2, but c0ffee0, the tip of trunk, states it, " \
                                 "with no run of ci.yml, so Cutter doesn't release v0.4.0 from 4f2a9c1, and " \
                                 "started ci.yml there\n"
  end

  def test_leaves_a_tip_that_has_a_run_to_that_run
    tip({ GEM => version("0.4.0") })
    declare(version("0.3.2"), runs: { TIP => [self.class.run_for("workflow_dispatch")] })
    run_untagged

    assert_empty started
  end

  def test_counts_no_run_of_a_pull_request
    tip({ GEM => version("0.4.0") })
    declare(version("0.3.2"), runs: { TIP => [self.class.run_for("pull_request")] })
    run_untagged

    assert_equal [["ci.yml", "trunk"]], started
  end

  def test_warns_when_the_workflow_does_not_start
    tip({ GEM => version("0.4.0") })
    @github = Undispatchable.new(**HELD, jobs: PASSED, files: github_files)
    run_untagged

    assert_includes annotations, "and ci.yml did not start there: GitHub answered 503; the next run on trunk " \
                                 "tests c0ffee0"
  end

  private

  def github_files
    HELD.fetch(:files).merge([".config/cutter.yml", SHA] => SETTINGS, [GEM, SHA] => version("0.3.2"))
  end
end
