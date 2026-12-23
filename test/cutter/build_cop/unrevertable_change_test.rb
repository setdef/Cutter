# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopUnrevertableChangeTest < BuildCopTestCase
  def test_reports_a_commit_that_changes_a_workflow_file
    hold(files: { BROKE.sha => ["lib/invoice.rb", ".github/workflows/ci.yml"] })

    assert_reported("it changes .github/workflows/ci.yml, and GitHub refuses a push made with the run's token that " \
                    "changes a workflow file")
  end

  def test_reverts_a_commit_that_changes_a_file_beside_the_workflows
    hold(files: { BROKE.sha => [".github/actionlint.yaml", ".github/workflows.md"] })

    assert_equal "revert", decision.action
  end

  def test_reverts_a_commit_that_changes_a_file_in_a_folder_of_the_same_name_deeper_down
    hold(files: { BROKE.sha => ["docs/.github/workflows/ci.yml"] })

    assert_equal "revert", decision.action
  end

  def test_reports_a_commit_whose_revert_conflicts
    @clones = FakeClones.new(conflicts: %w[lib/invoice.rb README.md])

    assert_reported("its revert doesn't apply cleanly to trunk as it stands: it conflicts in lib/invoice.rb and " \
                    "README.md")
  end

  def test_asks_for_the_files_of_no_commit_it_refuses_for_its_kind
    culprit = commit("merge", "Merge branch 'csv'", parents: 2)
    hold(trunk: [PASSED, culprit], runs: [again(2, culprit, "failure"), RUNS.last])
    decision

    assert_equal %i[attempt_jobs commits commits], github.requests
  end

  private

  def assert_reported(reason)
    assert_equal [["report", BROKE.sha, "2"], "**trunk**: CI run [2](#{PAGE}/2) failed. #{BROKE.short} is the only " \
                                              "commit it tested since the last passing run, and the build cop " \
                                              "doesn't revert it: #{reason}. trunk stays red until a person fixes it."],
                 [outputs, decision.summary]
  end
end
