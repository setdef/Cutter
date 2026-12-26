# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitAheadTest < VersionCommitTestCase
  include IssueChanges

  STATES_HIGHER = "lib/invoice/version.rb states 1.0.0, higher than 0.4.0, which this run previews as v0.4.0, so " \
                  "Cutter writes nothing into the version files at 4f2a9c1 and releases nothing from 4f2a9c1 as " \
                  "v0.4.0: it lowers only a version that it wrote, " \
                  "and never below one that a person wrote. To release v0.4.0, write 0.4.0 there\n"

  def test_writes_nothing_and_releases_nothing_when_a_file_states_a_higher_version
    ahead("1.0.0")
    run_untagged

    assert_equal [[], [], [], 0], [written, github.created, github.published, checkout.fetches]
  end

  def test_says_which_file_states_what_and_which_version_the_run_previews
    ahead("1.0.0")
    run_untagged

    assert_includes annotations, "::notice::#{STATES_HIGHER}"
  end

  def test_files_no_issue_for_a_version_that_a_person_chose
    ahead("1.0.0")

    assert_equal [0, []], [run_untagged({ "CUTTER_ISSUES" => "true" }), filed_titles]
  end

  def test_compares_the_numbers_and_not_the_text
    ahead("0.10.0")
    run_untagged

    assert_equal [[], 0], [written, checkout.fetches]
  end

  def test_still_writes_a_version_that_is_lower
    ahead("0.3.10")
    run_untagged

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end

  private

  def ahead(number)
    stated = { GEM => version(number) }
    declare(stated.fetch(GEM))
    tip(stated)
  end
end
