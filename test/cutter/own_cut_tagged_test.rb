# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"

class OwnCutTaggedTest < OwnCutTestCase
  # Runs that have the commit already.

  def test_tags_the_runs_commit_when_its_files_state_the_version
    declare(version("0.4.0"), settings: UNTESTED)
    run_untagged(NOTHING_DOWNLOADED)

    assert_equal [[], [["v0.4.0", SHA]]], [github.cut, github.created.map { [it.tag, it.commit] }]
  end

  def test_publishes_from_the_tag_that_an_earlier_try_made
    cut(beside: { CUT => SHA }, tags: { **HELD.fetch(:tags), "v0.4.0" => CUT })
    run_own

    assert_equal [[], [], ["v0.4.0"]], [github.cut, github.created, github.published.map(&:tag)]
  end
end
