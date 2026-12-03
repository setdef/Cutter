# frozen_string_literal: true

require "test_helper"
require "support/build_cop_issues_test_case"

class BuildCopCommandSetupStopTest < BuildCopIssuesTestCase
  PROBLEM = "the app-id input is set, but the build cop got no app-private-key secret"

  class Tokenless < FakeCI
    def problem = "the build cop got no GitHub token on standard input"
  end

  def test_files_the_setup_issue_for_an_app_it_cant_use_and_succeeds
    assert_equal [0, ["The build cop's setup stops every run"]], [command(ISSUES), filed.map(&:title)]
  end

  def test_writes_the_apps_problem_in_the_issue
    command(ISSUES)

    assert_includes body, "```text\n#{PROBLEM}\n```"
  end

  def test_still_writes_the_apps_problem_as_an_error
    command(ISSUES)

    assert_equal "::error::#{PROBLEM}\n", out.string
  end

  def test_fails_as_before_with_revert_false
    assert_equal [1, [], 0], [command(ISSUES.merge("CUTTER_REVERT" => "false")), tracker.changes, tracker.lists]
  end

  def test_fails_without_a_token_and_files_nothing_since_it_has_none_to_file_with
    @github = Tokenless.new

    assert_equal [1, [], 0], [command(ISSUES), tracker.changes, tracker.lists]
  end

  private

  def app = @app ||= FakeApp.new(PROBLEM)
end
