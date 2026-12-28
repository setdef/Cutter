# frozen_string_literal: true

require "test_helper"
require "cutter/git"
require "support/reverted_trunk"
require "support/untagged_test_case"

class ReleaseCommandUntaggedJudgedTest < UntaggedTestCase
  # git's word on whether the commit that names another undoes it.
  Judge = Data.define(:answer) do
    def undoes?(*) = answer.call
  end

  def initialize(name)
    super
    @judge = nil
    held(**RevertedTrunk::HELD)
  end

  def test_releases_past_a_commit_that_names_another_and_doesnt_undo_it
    judging { false }

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_releases_nothing_when_git_cant_tell
    judging { raise Cutter::GitFailure, "git fetch failed" }

    assert_released_nothing_and_warns("git fetch failed; a later run for trunk releases what this one left")
  end

  def test_finishes_a_release_whose_tag_is_out
    held(**RevertedTrunk::HELD, tags: HELD.fetch(:tags).merge("v0.4.0" => SHA))
    judging { true }

    assert_equal [[], ["v0.4.0"]], [github.created, github.published.map(&:tag)]
  end

  private

  def run_with(overrides = {}) = super(overrides, ->(_branch) { @judge })

  def judging(&answer)
    @judge = Judge.new(answer)
    run_untagged
  end
end
