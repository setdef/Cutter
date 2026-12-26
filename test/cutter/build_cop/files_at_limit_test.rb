# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/files_at_limit"

class BuildCopFilesAtLimitTest < BuildCopTestCase
  include FilesAtLimit

  def test_reports_a_commit_whose_files_github_lists_up_to_its_limit_with_no_workflow_file_among_them
    listed(BROKE, at_limit)

    assert_reported("it may change a workflow file, since it changes 3,000 files or more, the most GitHub lists, " \
                    "and none of the 3,000 listed is one, and GitHub refuses a push made with the run's token that " \
                    "changes a workflow file")
  end

  def test_names_the_workflow_file_of_a_commit_whose_files_are_listed_up_to_the_limit
    listed(BROKE, ["lib/invoice.rb", ".github/workflows/ci.yml"] + at_limit.drop(2))

    assert_reported("it changes .github/workflows/ci.yml, and GitHub refuses a push made with the run's token that " \
                    "changes a workflow file")
  end

  def test_reverts_a_commit_whose_files_are_all_listed_one_short_of_the_limit
    listed(BROKE, at_limit.drop(1))

    assert_equal "revert", decision.action
  end

  def test_says_it_may_change_a_workflow_file_when_it_reverts_with_an_app
    listed(BROKE, at_limit)
    hold(app: true)

    assert_match(/with the GitHub App's token, since it may change a workflow file\. GitHub starts CI/,
                 decision.summary)
  end

  private

  def listed(commit, files) = hold(files: { commit.sha => files })

  def assert_reported(reason)
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. #{BROKE.short} is the only commit it tested since the " \
                 "last passing run, though the commit before it, #{PASSED.short}, wasn't tried again, and the build " \
                 "cop doesn't revert it: #{reason}. trunk stays red until a person fixes it.", decision.summary
  end
end
