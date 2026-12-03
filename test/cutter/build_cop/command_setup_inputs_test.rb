# frozen_string_literal: true

require "test_helper"
require "support/build_cop_issues_test_case"

class BuildCopCommandSetupInputsTest < BuildCopIssuesTestCase
  TITLE = "The build cop's setup stops every run"
  DAYS = ISSUES.merge("CUTTER_DAYS" => "three").freeze

  def test_files_the_setup_issue_for_a_days_input_it_cant_read_and_asks_github_nothing
    status = command(DAYS)

    assert_equal [0, [TITLE], []], [status, filed.map(&:title), github.requests]
  end

  def test_says_in_the_issue_what_to_change
    command(DAYS)

    assert_includes body, "set the `days` input to a number above 0 and at most 400"
  end

  def test_files_the_setup_issue_for_a_git_older_than_the_build_cop_needs
    @github = FakeCI.new(error: Cutter::OldGit.new("the build cop needs git 2.40 or later"))

    assert_equal [0, [TITLE]], [command(ISSUES), filed.map(&:title)]
  end

  def test_doesnt_say_it_asked_github_nothing_for_a_git_it_met_after_reading_the_runs
    @github = FakeCI.new(error: Cutter::OldGit.new("the build cop needs git 2.40 or later"))
    command(ISSUES)

    assert_includes body, "checked its setup before it took a step"
  end
end
