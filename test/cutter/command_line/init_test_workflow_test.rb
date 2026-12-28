# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"
require "support/symbolic_links"

class InitTestWorkflowTest < InitTestCase
  TWO = "cutter: .github/workflows/lint.yml and .github/workflows/test.yml run on pushes to trunk; pass --workflow " \
        "FILE for the one with your tests\n"

  def test_asks_which_of_two_workflows_runs_the_tests
    two
    answer("two\n3\n2\n")

    assert_equal "Which workflow runs your tests?\n  1  .github/workflows/lint.yml\n  2  .github/workflows/test.yml\n" \
                 "Answer 1 or 2: Answer 1 or 2: Answer 1 or 2: ", init[2]
    assert_includes cop, "workflow: test.yml\n"
  end

  def test_refuses_to_choose_without_a_terminal
    two

    assert_equal [2, "", TWO, nil], init
  end

  def test_refuses_when_standard_input_ends_with_no_answer
    two
    answer("")

    assert_equal 2, init.first
  end

  def test_takes_the_workflow_it_is_given
    two
    ["test.yml", ".github/workflows/test.yml"].each do |name|
      init("--workflow", name)

      assert_includes cop, "workflow: test.yml\n"
    end
  end

  def test_refuses_a_workflow_that_is_not_there
    assert_equal [2, "", "cutter: no workflow at .github/workflows/ci.yml\n", nil], init("--workflow", "ci.yml")
  end

  def test_takes_the_one_that_has_a_job_of_cutters
    two
    workflow("test.yml", "on: push\njobs: {p: {uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0}}\n")
    init

    assert_includes cop, "workflow: test.yml\n"
  end

  private

  def two
    workflow("lint.yml", "on: push\n")
    workflow("test.yml", "on: [push, pull_request]\n")
  end
end
