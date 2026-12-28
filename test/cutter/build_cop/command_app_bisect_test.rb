# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"
require "support/refused_try"

class BuildCopCommandAppBisectTest < BuildCopCommandTestCase
  include RefusedTry

  FIRST = commit("reads TSV")
  SHA = FIRST.sha
  BRANCH = "bisect/#{SHA}".freeze

  def test_bisects_a_batch_with_a_workflow_change_with_the_apps_token_once_github_refused_the_runs
    hold(app: true, trunk: [PASSED, FIRST, BROKE], files: { SHA => [".github/workflows/ci.yml"] })
    forbid(:create_branch)

    assert_equal [0, [FakeCI::AppCreated.new(BRANCH, SHA), FakeCI::Started.new("ci.yml", BRANCH)]],
                 [command({ "CUTTER_REVERT" => "true" }), github.changes]
  end
end
