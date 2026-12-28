# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"
require "support/symbolic_links"

class InitTestWorkflowTest < InitTestCase
  TWO = "cutter: .github/workflows/lint.yml and .github/workflows/test.yml run on pushes to trunk; pass --workflow " \
        "FILE for the one with your tests\n"

  def test_asks_which_of_two_workflows_runs_the_tests
    two
    answer("3\n2\n")

    assert_equal "Which workflow runs your tests?\n  1  .github/workflows/lint.yml\n  2  .github/workflows/test.yml\n" \
                 "Answer 1 or 2: Answer 1 or 2: ", init[2]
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
    init("--workflow", "test.yml")

    assert_includes cop, "workflow: test.yml\n"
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

  def test_passes_over_a_workflow_that_doesnt_run_on_pushes_to_trunk
    { "a.yml" => "on: pull_request\n", "b.yml" => "on: {push: {tags: [v1]}}\n",
      "c.yml" => "on: {push: {branches: [x]}}\n",
      "d.yml" => "on: {push: {branches-ignore: [tr*]}}\n", "e.yml" => "[1]\n", "f.yml" => "jobs: [\n",
      "test.yml" => "on: {push: {branches: [\"tr*\"]}}\n" }.each do |name, text|
      workflow(name, text)
    end
    init

    assert_includes cop, "workflows: [\".github/workflows/test.yml\"]\n"
  end

  def test_refuses_a_workflow_of_cutters_that_it_cant_read
    workflow("ci.yml", "x: [\n  # setdef/Cutter/.github/workflows/prepare.yml\n")

    assert_match(%r{\Acutter: can't read \.github/workflows/ci\.yml: it is not YAML}, init[2])
  end

  def test_reads_no_workflow_that_is_a_symbolic_link
    add(".github/workflows/keep" => "", "elsewhere/ci.yml" => "on: push\n")

    assert_equal [2, "", "cutter: .github/workflows/ci.yml is a symbolic link, or is in a folder that is one, and " \
                         "cutter init reads no workflow through one\n"],
                 linked(".github/workflows/ci.yml" => "elsewhere/ci.yml")
  end

  def test_writes_no_file_through_a_folder_that_is_a_symbolic_link
    add("elsewhere/keep" => "")

    assert_equal [2, "", "cutter: can't write .config/cutter.yml: .config is a symbolic link, or is in one\n"],
                 linked(".config" => "elsewhere")
  end

  private

  def two
    workflow("lint.yml", "on: push\n")
    workflow("test.yml", "on: [push, pull_request]\n")
  end

  def linked(links)
    open_repository do |root|
      SymbolicLinks.make(root, links)
      cutter("init", "-C", root)
    end
  end
end
