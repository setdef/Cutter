# frozen_string_literal: true

require "json"
require "test_helper"
require "support/init_workflows_test_case"

class InitJsonTest < InitWorkflowsTestCase
  def test_writes_its_answer_as_one_json_document
    assert_equal({ "path" => ".config/cutter.yml", "written" => true, "text" => "#{SCHEMA}{}\n", "delete" => [],
                   "keep" => [], "add" => JOBS[/  version:.*issues: write\n/m] },
                 JSON.parse(init("--json")[1]))
  end

  def test_lists_each_input_to_delete_and_to_keep
    workflow("ci.yml", RELEASE.sub("title: Invoice", "title: ${{ vars.TITLE }}"))
    workflow("build-cop.yml", BUILD_COP)
    answer = JSON.parse(init("--json")[1])

    assert_equal [[{ "file" => ".github/workflows/build-cop.yml", "job" => "build-cop", "input" => "branches" },
                   { "file" => ".github/workflows/build-cop.yml", "job" => "build-cop", "input" => "days" }],
                  [".github/workflows/ci.yml", "release", "title",
                   "its value is an expression, which GitHub works out only in a run"]],
                 [answer["delete"], answer["keep"][1].values]
  end
end
