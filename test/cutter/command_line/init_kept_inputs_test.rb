# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

class InitKeptInputsTest < InitWorkflowsTestCase
  KEPT = <<~TEXT
    Wrote .config/cutter.yml.

    Delete these inputs from your workflows, which .config/cutter.yml holds now:
      .github/workflows/build-cop.yml, job build-cop: branches, days

    Keep these inputs. Cutter reads the release settings, and the build cop's, each all from .config/cutter.yml or all from the inputs, so one that can't move keeps the others with it:
      .github/workflows/ci.yml, job version: changelog
      .github/workflows/ci.yml, job release: title (its value is an expression, which GitHub works out only in a run), changelog, record-command

    Next, delete those inputs, run cutter lint to check .config/cutter.yml, then commit your changes and push them.
  TEXT

  EXPRESSION = "title: ${{ github.event.repository.name }}"

  def test_keeps_every_release_input_when_one_is_an_expression
    workflow("ci.yml", RELEASE.sub("title: Invoice", EXPRESSION))
    workflow("build-cop.yml", BUILD_COP)

    assert_equal [0, KEPT, "#{CALLED_SCHEMA}build-cop:\n  branches: [\"trunk\", \"main\"]\n  days: 0.5\n"],
                 init.values_at(0, 1, 3)
  end

  def test_writes_no_file_when_nothing_can_move
    workflow("ci.yml", RELEASE.sub("title: Invoice", EXPRESSION))

    assert_equal [1, "", "cutter: wrote no .config/cutter.yml: the release job in .github/workflows/ci.yml gives " \
                         "title, and its value is an expression, which GitHub works out only in a run, and Cutter " \
                         "reads the release settings all from the file or all from the inputs, so the project " \
                         "stays on its inputs\n", nil],
                 init
  end

  def test_keeps_a_value_of_the_wrong_type
    workflow("build-cop.yml", BUILD_COP.sub("days: 0.5", "days: \"3\""))

    assert_includes init[2],
                    "build-cop.yml gives days, and its value is not a number, and Cutter reads the build cop's settings"
  end

  def test_keeps_packages_cutter_cant_read
    workflow("ci.yml", RELEASE.sub("artifact: release", "packages: invoice/"))

    assert_includes init[2], "ci.yml gives packages, and Cutter can't read its value: the packages input's line " \
                             "invoice/ has no changelog path after its tag prefix"
  end

  def test_refuses_two_jobs_that_give_one_setting_two_values
    workflow("ci.yml", RELEASE.sub("changelog: docs/CHANGELOG.md", "changelog: CHANGES.md"))

    assert_equal [2, "", "cutter: the version job in .github/workflows/ci.yml gives changelog \"CHANGES.md\", and " \
                         "the release job in .github/workflows/ci.yml gives \"docs/CHANGELOG.md\"; give both one " \
                         "value, and run cutter init again\n", nil],
                 init
  end

  def test_refuses_a_workflow_that_calls_cutter_and_that_it_cant_read
    workflow("ci.yml", "#{RELEASE}x: &title Invoice\ny: *title\n")

    assert_equal [2, "", "cutter: can't read .github/workflows/ci.yml: Psych, Ruby's YAML reader, refuses it: " \
                         "Alias parsing was not enabled. To enable it, pass `aliases: true` to `Psych::load` or " \
                         "`Psych::safe_load`.; cutter init reads each workflow that names Cutter's for the " \
                         "inputs to move\n", nil],
                 init
  end

  def test_skips_a_workflow_that_names_none_of_cutters_and_that_it_cant_read
    workflow("lint.yml", "jobs: [\n")

    assert_equal [0, "#{SCHEMA}{}\n"], init.values_at(0, 3)
  end
end
