# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/files_at_limit"

class BuildCopFilesAtLimitTest < BuildCopTestCase
  include FilesAtLimit

  def test_says_that_a_commit_whose_files_github_lists_up_to_its_limit_may_change_a_workflow_file
    listed(BROKE, at_limit)

    assert_includes decision.summary, "Since it may change a workflow file, GitHub may refuse the run's token"
  end

  def test_says_nothing_of_it_for_a_commit_whose_files_are_all_listed_one_short_of_the_limit
    listed(BROKE, at_limit.drop(1))

    refute_includes decision.summary, "workflow file"
  end

  private

  def listed(commit, files) = hold(files: { commit.sha => files })
end
