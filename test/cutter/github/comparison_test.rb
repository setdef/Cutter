# frozen_string_literal: true

require "test_helper"
require "json"
require "cutter/github/comparison"

class GitHubComparisonTest < Minitest::Test
  # What GitHub says of a commit whose parent, and the head it is compared
  # with, is PARENT.
  PARENT = "1" * 40
  SUBJECT = "chore: write v0.4.0 into the version files"

  def self.place(message)
    base = { sha: "2" * 40, commit: { message: }, parents: [{ sha: PARENT }] }
    answer = { status: "behind", base_commit: base, merge_base_commit: { sha: PARENT } }
    Cutter::GitHub::Comparison.new(JSON.parse(JSON.generate(answer))).place
  end

  def test_places_a_version_commit_over_its_parent
    assert_equal :over, GitHubComparisonTest.place(SUBJECT)
  end

  def test_places_a_commit_that_cutter_did_not_write_nowhere
    assert_nil GitHubComparisonTest.place("feat: read TSV")
  end
end
