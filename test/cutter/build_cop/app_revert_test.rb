# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopAppRevertTest < BuildCopTestCase
  SAID = "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit it tested " \
         "since the last passing run, #{BESIDE}, so the build cop reverts it, pushes the revert to trunk, and starts " \
         "CI there. " \
         "Since it changes a workflow file, GitHub may refuse the run's token that push, and the build cop then ".freeze

  def initialize(name)
    super
    hold(files: { BROKE.sha => ["lib/invoice.rb", ".github/workflows/ci.yml"] })
  end

  def test_reverts_a_commit_that_changes_a_workflow_file_with_or_without_an_app
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_it_pushes_with_the_apps_token_where_github_refuses_the_runs
    hold(app: true)

    assert_equal "#{SAID}pushes with the GitHub App's token.", decision.summary
  end

  def test_says_it_leaves_the_commit_to_a_person_there_without_an_app
    assert_equal "#{SAID}leaves the commit to a person.", decision.summary
  end
end
