# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandNextTest < ReleaseCommandTestCase
  # The changelog of a commit that landed after the one that prepare made.
  WAITING = InvoiceChangelog::RECORDED.sub("## [Unreleased]\n", "## [Unreleased]\n\n### Fixed\n\n- Another.\n").freeze

  def test_starts_a_run_for_what_came_meanwhile
    held(trunk: [RELEASED, PREPARED, LATER], files: { ["CHANGELOG.md", LATER] => WAITING },
         tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED }, releases: %w[v0.3.2 v0.4.0])
    release

    assert_equal ["trunk"], started
  end

  def test_starts_no_run_when_nothing_waits
    release

    assert_empty started
  end

  def test_leaves_what_waits_to_the_build_cop_when_the_version_didnt_come_out
    # A run would find Cutter's commit in the way until it is taken back.
    held(jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last], trunk: [RELEASED, PREPARED, LATER],
         messages: { PREPARED => "chore: release v0.4.0" }, files: { ["CHANGELOG.md", LATER] => WAITING })
    release

    assert_empty started
  end

  def test_starts_a_run_once_a_red_branch_is_green
    held(trunk: [RELEASED, LATER], files: { ["CHANGELOG.md", LATER] => InvoiceChangelog::TAGGED })
    release({ "GITHUB_SHA" => LATER }, note: { red: true })

    assert_equal ["trunk"], started
  end

  def test_starts_no_run_while_the_branch_stays_red
    held(jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last], trunk: [RELEASED, LATER],
         files: { ["CHANGELOG.md", LATER] => InvoiceChangelog::TAGGED })
    release({ "GITHUB_SHA" => LATER }, note: { red: true })

    assert_empty started
  end

  def test_starts_the_per_push_workflow_too
    held(trunk: [RELEASED, PREPARED, LATER], tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED },
         releases: %w[v0.3.2 v0.4.0],
         files: { ["CHANGELOG.md", LATER] => WAITING,
                  [".config/cutter.yml", RELEASED] => "per-push-workflow: per-push.yml\n" })
    release

    assert_equal %w[release.yml per-push.yml], github.requests.grep(FakeGitHub::Started).map(&:workflow)
  end
end
