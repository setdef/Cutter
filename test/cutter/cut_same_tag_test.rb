# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"

class CutSameTagTest < CutTestCase
  # Someone pushed v0.4.0 on the run's commit, whose version file states
  # 0.3.2, after the run had cut 0.4.0 from it.
  PUSHED = { tags: { **HELD.fetch(:tags), "v0.4.0" => SHA } }.freeze

  def test_leaves_a_tag_that_somebody_pushed_to_the_run_for_it
    cut(**PUSHED)
    run_cut

    assert_equal [[], []], [github.created, github.published]
    assert_includes annotations, "::notice::v0.4.0 points at 4f2a9c1, which this run didn't build"
  end

  def test_records_a_release_that_somebody_made_of_the_tag_where_the_tag_is
    cut(**PUSHED, releases: ["v0.3.2", "v0.4.0"])
    run_cut

    assert_includes outputs, "record-tag=v0.4.0\nrecord-commit=#{SHA}\n"
  end
end
