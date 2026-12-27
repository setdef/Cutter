# frozen_string_literal: true

require "test_helper"
require "support/version_commit_test_case"

class VersionCommitTest < VersionCommitTestCase
  def test_writes_the_version_into_the_declared_files_and_releases_nothing
    run_untagged

    assert_equal [[["chore: write v0.4.0 into the version files", version("0.4.0")]], [], []],
                 [written, github.created, github.published]
  end

  def test_starts_the_workflow_on_the_branch_after_a_push_with_the_runs_token
    run_untagged

    assert_equal [["ci.yml", "trunk"]], started
  end

  def test_says_what_the_files_state_and_where_it_wrote_them
    run_untagged

    assert_includes annotations, "::notice::the version files at 4f2a9c1 don't all state 0.4.0: " \
                                 "lib/invoice/version.rb states 0.3.2, so Cutter doesn't release v0.4.0 from " \
                                 "4f2a9c1: it wrote v0.4.0 into them in c0ffee1 on trunk, and started ci.yml there\n"
  end

  def test_releases_a_commit_whose_files_state_its_version
    declare(version("0.4.0"))
    run_untagged

    assert_equal [[], ["v0.4.0"], 0], [written, github.published.map(&:tag), checkout.fetches]
  end

  def test_writes_the_version_when_releases_without_a_tag_are_off
    run_untagged({ "CUTTER_RELEASE_WITHOUT_TAG" => "false" })

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end
end
