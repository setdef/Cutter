# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

class InitWorkflowReadingTest < InitWorkflowsTestCase
  def test_reads_a_workflow_named_with_yaml
    workflow("build-cop.yaml", BUILD_COP)

    assert_includes init.last, "days: 0.5"
  end

  def test_asks_nothing_of_a_repository_whose_workflows_call_cutter
    add("gems/invoice/CHANGELOG.md" => "# Changelog\n")
    tag("invoice/v0.1.0")
    workflow("ci.yml", RELEASE.sub(/ +changelog: docs.*\n/, ""))

    assert_equal [0, ""], init("--no-input").values_at(0, 2)
  end

  def test_refuses_an_answer_the_workflows_give
    workflow("ci.yml", RELEASE)

    assert_equal [2, "", "cutter: .github/workflows/ci.yml calls Cutter's release or version workflow, whose inputs " \
                         "say what the repository releases; leave out --changelog and --package\n", nil],
                 init("--changelog", "CHANGELOG.md")
  end

  def test_pins_the_schema_at_cutters_commit_when_the_workflows_pin_no_one_commit
    workflow("ci.yml", RELEASE.sub("version.yml@#{CALLED}", "version.yml@v0.8.3"))

    assert_equal SCHEMA, init.last.lines.first
  end

  def test_reads_no_job_that_calls_another_repositorys_workflow
    workflow("ci.yml", RELEASE.gsub("setdef/Cutter/", "acme/Cutter/").gsub("uses: setdef", "uses: ./x"))

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_reads_cutters_name_in_any_case
    workflow("build-cop.yml", BUILD_COP.sub("setdef/Cutter", "SetDef/cutter"))

    assert_includes init.last, "days: 0.5"
  end
end
