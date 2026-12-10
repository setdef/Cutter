# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/files_at_limit"

class BuildCopBisectFilesAtLimitTest < BisectTestCase
  include FilesAtLimit

  def test_reports_a_batch_with_a_commit_whose_files_github_lists_up_to_its_limit
    hold(files: { THIRD.sha => at_limit })

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It tested 4 commits since the last passing run, and " \
                 "#{THIRD.short} may change a workflow file, since it changes 3,000 files or more, the most " \
                 "GitHub lists, and none of the 3,000 listed is one, so a `bisect/` branch at a commit before it " \
                 "would hold a workflow file that trunk doesn't, and GitHub refuses to make such a branch with the " \
                 "run's token. The build cop doesn't bisect them. trunk stays red until a person fixes it.",
                 decision.summary
  end

  def test_bisects_such_a_batch_with_an_app
    hold(app: true, files: { THIRD.sha => at_limit })

    assert_equal "bisect", decision.action
  end
end
