# frozen_string_literal: true

require "test_helper"
require "support/workflow_revert_test_case"
require "support/files_at_limit"

class BuildCopRefusedWorkflowRevertTest < WorkflowRevertTestCase
  include FilesAtLimit

  NEEDS = "and the push of its revert needs a GitHub App: GitHub refused the push to trunk\\: \\[remote rejected\\] " \
          "(refusing to allow a GitHub App to create or update workflow)"

  def initialize(name)
    super
    refuse
  end

  def test_reports_a_commit_whose_revert_github_refuses_the_runs_token_without_an_app
    assert_equal [["report", nil], [:push], []], [taken, pushes, github.changes]
    assert_reported("it changes .github/workflows/ci.yml, #{NEEDS}")
  end

  def test_names_the_workflow_file_of_a_commit_whose_files_are_listed_up_to_the_limit
    hold(files: { BROKE.sha => ["lib/invoice.rb", ".github/workflows/ci.yml"] + at_limit.drop(2) })
    taken

    assert_reported("it changes .github/workflows/ci.yml, #{NEEDS}")
  end

  def test_reports_a_commit_whose_files_github_lists_up_to_its_limit_with_no_workflow_file_among_them
    hold(files: { BROKE.sha => at_limit })
    taken

    assert_reported("it may change a workflow file, since it changes 3,000 files or more, the most GitHub lists, and " \
                    "none of the 3,000 listed is one, #{NEEDS}")
  end

  def test_shows_the_path_of_the_workflow_file_as_the_text_it_is
    hold(files: { BROKE.sha => [".github/workflows/_x_<b>\n# Heading.yml"] })
    taken

    assert_includes last.decision.summary, "it changes .github/workflows/\\_x\\_\\<b\\> \\# Heading.yml, and"
  end

  private

  def assert_reported(reason)
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. #{BROKE.short} is the only commit it tested since the " \
                 "last passing run, #{BESIDE}, and the build cop doesn't revert it: #{reason}. trunk stays red until " \
                 "a person fixes it.", last.decision.summary
  end
end
