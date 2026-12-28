# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

class InitOddInputsTest < InitWorkflowsTestCase
  def test_reads_no_call_from_a_workflow_with_no_jobs_mapping
    workflow("list.yml", "- setdef/Cutter/.github/workflows/release.yml@#{CALLED}\n")
    workflow("push.yml", "on: push\njobs: [setdef/Cutter/.github/workflows/release.yml@#{CALLED}]\n")

    assert_equal [0, "#{SCHEMA}{}\n"], init.values_at(0, 3)
  end

  def test_reads_no_input_from_a_job_whose_with_is_no_mapping
    workflow("odd.yml", "jobs:\n  a: 1\n  b:\n    uses: setdef/Cutter/.github/workflows/build-cop.yml@#{CALLED}\n    " \
                        "with: trunk\n")

    assert_equal [0, "#{CALLED_SCHEMA}{}\n"], init.values_at(0, 3)
  end

  def test_keeps_a_title_that_is_no_string
    workflow("ci.yml", RELEASE.sub("title: Invoice", "title: 3"))

    assert_includes init[2], "gives title, and its value is not a string"
  end

  def test_keeps_a_release_without_tag_that_is_no_boolean
    workflow("ci.yml", RELEASE.sub("artifact: release", "release-without-tag: \"yes\""))

    assert_includes init[2], "gives release-without-tag, and its value is not true or false"
  end
end
