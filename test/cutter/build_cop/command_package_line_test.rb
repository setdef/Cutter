# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandPackageLineTest < BuildCopCommandTestCase
  LINE = "invoice/release/1.0"
  # A repository of two packages, one of whose prefixes is no folder.
  PACKAGES = <<~YAML
    packages:
      - {prefix: invoice/, changelog: invoice/CHANGELOG.md}
      - {prefix: receipt-, changelog: receipt/CHANGELOG.md}
  YAML
  GREEN = [ci_run(5, PASSED, "success")].freeze
  CARRIED = commit("carried", "fix: round half to even\n\n(cherry picked from commit #{'a' * 40})\n")
  MADE = commit("made", "chore: release invoice/v1.0.1\n\n#{PAGE}/2 made this commit.\n")

  def test_reverts_a_fix_that_cutter_carried_to_a_packages_release_branch_and_that_fails_there
    assert_reverted(CARRIED, again(2, CARRIED, "failure"))
  end

  def test_takes_back_a_version_that_didnt_come_out_of_a_packages_release_branch
    assert_reverted(MADE, again(2, PASSED, "failure"))
  end

  def test_guards_the_release_branch_of_a_package_whose_prefix_is_no_folder
    on_line("receipt-release/1.0", trunk: [PASSED, BROKE], runs: RUNS)

    assert_includes summary, "**receipt-release/1.0**"
  end

  def test_does_nothing_about_a_packages_release_branch_that_is_gone
    hold(settings: PACKAGES)
    @github = FakeCIAttempts.new(**world, runs: { LINE => RUNS, "trunk" => GREEN, **TRIED })

    assert_equal [0, "action=none\ncommit=\nrun=\n"], [command, outputs]
    assert_equal [["trunk"], [], []], [summary.scan(/^- \*\*(\S+)\*\*/).flatten, github.changes, tracker.changes]
  end

  def test_leaves_alone_a_branch_that_no_package_releases_from
    on_line("sam/release/1.0", trunk: [PASSED, BROKE], runs: RUNS)

    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end

  private

  def assert_reverted(commit, failed)
    on_line(LINE, trunk: [PASSED, commit], runs: [failed, ci_run(1, PASSED, "success")])

    assert_includes outputs, "action=revert\ncommit=#{commit.sha}\n"
  end

  def on_line(line, trunk:, runs:)
    hold(settings: PACKAGES, trunk:, branch: line, names: ["trunk", line])
    @github = FakeCIAttempts.new(**world, runs: { line => runs, "trunk" => GREEN, **TRIED })
    command
  end
end
