# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandNoAppTest < BuildCopCommandTestCase
  # The commit that broke trunk changes a workflow file, and the caller gives
  # no App.
  REVERT = { "CUTTER_REVERT" => "true" }.freeze

  def initialize(name)
    super
    hold(files: { BROKE.sha => [".github/workflows/ci.yml"] })
  end

  def test_reports_a_workflow_change_that_github_refuses_without_an_app
    refuse_push

    assert_equal [1, [:push], "action=report\ncommit=#{BROKE.sha}\nrun=2\n"],
                 [command(REVERT), clones.events.grep(Symbol), outputs]
  end

  def test_says_that_the_push_needs_an_app_and_what_github_refused
    refuse_push
    command(REVERT)

    assert_includes out.string, "the build cop doesn't revert it: it changes .github/workflows/ci.yml, and the push " \
                                "of its revert needs a GitHub App: GitHub refused the push to trunk"
  end

  def test_reverts_a_workflow_change_without_an_app_where_github_takes_the_push
    assert_equal [0, [:push], [FakeCI::Started.new("ci.yml", "trunk")]],
                 [command(REVERT), clones.events.grep(Symbol), github.changes]
  end

  private

  def refuse_push = @clones = FakeClones.new(refusals: [FakeClones::WORKFLOWS])
end
