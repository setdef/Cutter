# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopAppRevertTest < BuildCopTestCase
  def initialize(name)
    super
    hold(app: true, files: { BROKE.sha => ["lib/invoice.rb", ".github/workflows/ci.yml"] })
  end

  def test_reverts_a_commit_that_changes_a_workflow_file_with_an_app
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_it_pushes_the_revert_with_the_apps_token
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit it " \
                 "tested since the last passing run, #{BESIDE}, so the build cop reverts it and pushes the revert to " \
                 "trunk with the GitHub App's token, since it changes a workflow file. GitHub starts CI there for " \
                 "the push.",
                 decision.summary
  end
end
