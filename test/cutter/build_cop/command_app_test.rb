# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandAppTest < BuildCopCommandTestCase
  REVERT = { "CUTTER_REVERT" => "true" }.freeze

  class Misnamed < FakeCI
    def problem = "the app-id input is set, but the build cop got no app-private-key secret"
  end

  def initialize(name)
    super
    hold(files: { BROKE.sha => [".github/workflows/ci.yml"] })
  end

  def test_pushes_a_workflow_change_with_the_apps_credentials_and_starts_no_ci
    hold(app: true)

    assert_equal [0, [:app_push], []], [command(REVERT), clones.events.grep(Symbol), github.changes]
  end

  def test_bisects_a_batch_with_a_workflow_change_with_the_apps_token
    first = commit("reads TSV")
    sha = first.sha
    hold(app: true, trunk: [PASSED, first, BROKE], files: { sha => [".github/workflows/ci.yml"] })
    branch = "bisect/#{sha}"

    assert_equal [0, [FakeCI::AppCreated.new(branch, sha), FakeCI::Started.new("ci.yml", branch)]],
                 [command(REVERT), github.changes]
  end

  def test_reports_a_workflow_change_without_an_app
    assert_equal [1, []], [command(REVERT), clones.events.grep(Symbol)]
  end

  def test_stops_for_an_app_it_cant_use_and_asks_nothing
    @github = Misnamed.new

    assert_equal [1, "::error::the app-id input is set, but the build cop got no app-private-key secret\n", []],
                 [command(REVERT), out.string, github.requests]
  end
end
