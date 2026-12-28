# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/untagged_test_case"

class ReleaseCommandMissingTrunkTest < UntaggedTestCase
  include IssueChanges

  # acme/invoice, whose mainline branch is `main`, with no key that says so.
  MAIN = HELD.merge(trunk: [], branches: { "main" => HELD.fetch(:trunk), "release/1.0" => HELD.fetch(:trunk) }).freeze
  ISSUES = { "CUTTER_ISSUES" => "true", "GITHUB_REF_NAME" => "main" }.freeze
  TITLE = "Cutter can't find your mainline branch"
  MISSING = "GitHub has no branch trunk, which Cutter takes for your mainline branch, so Cutter releases nothing: " \
            "give that branch's name as trunk in .config/cutter.yml, such as trunk: main"

  def initialize(name)
    super
    @github = FakeGitHub.new(**MAIN, jobs: PASSED)
  end

  def test_releases_nothing_warns_and_files_an_issue
    status = run_untagged(ISSUES)

    assert_equal [0, [TITLE]], [status, filed_titles]
    assert_released_nothing_and_warns(MISSING)
    assert_equal "published=false\nrecord=false\n", outputs
  end

  def test_says_so_in_a_run_for_a_feature_branch_too
    assert_equal [0, [TITLE]], [run_untagged(ISSUES.merge("GITHUB_REF_NAME" => "feature/csv")), filed_titles]
  end

  def test_holds_a_release_lines_run_and_says_where_it_reads_the_name
    run_untagged(ISSUES.merge("GITHUB_REF_NAME" => "release/1.0", "CUTTER_DEFAULT_BRANCH" => "stable"))

    assert_released_nothing_and_warns("#{MISSING}; a run for a release branch reads the name on the default branch, " \
                                      "stable")
  end

  def test_leaves_the_branch_to_the_build_cop_in_a_run_for_one_of_its_own
    run_untagged(ISSUES.merge("GITHUB_REF_NAME" => "bisect/#{SHA}"))

    assert_equal [[], [:file]], [filed_titles, github.requests]
  end

  def test_closes_the_issue_once_a_run_releases_its_commit
    held
    @tracker = FakeTracker.new([IssueChanges.open(12, "release mainline")])

    assert_equal [0, [12]], [run_untagged({ "CUTTER_ISSUES" => "true" }), closed_numbers]
  end
end
