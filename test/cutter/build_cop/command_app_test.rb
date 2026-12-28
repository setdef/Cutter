# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandAppTest < BuildCopCommandTestCase
  REVERT = { "CUTTER_REVERT" => "true" }.freeze

  def initialize(name)
    super
    hold(files: { BROKE.sha => [".github/workflows/ci.yml"] })
  end

  def test_pushes_a_workflow_change_with_the_apps_credentials_once_github_refused_the_runs_and_starts_no_ci
    hold(app: true)
    refuse_push

    assert_equal [0, %i[push app_push], []], [command(REVERT), clones.events.grep(Symbol), github.changes]
  end

  def test_stops_for_an_app_it_cant_use_and_asks_nothing
    @app = FakeApp.new("the app-id input is set, but the build cop got no app-private-key secret")

    assert_equal [1, "::error::the app-id input is set, but the build cop got no app-private-key secret\n", []],
                 [command(REVERT), out.string, github.requests]
  end

  private

  def refuse_push = @clones = FakeClones.new(refusals: [FakeClones::WORKFLOWS])
end
