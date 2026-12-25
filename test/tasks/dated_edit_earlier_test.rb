# frozen_string_literal: true

require "test_helper"
require "tasks/dated_edit"

class DatedEditEarlierTest < Minitest::Test
  # The record of 0.2.0 on a branch whose changelog lacks other releases.
  RECORDED = ["## [0.2.0] - 2026-02-02", "", "### Fixed", "", "- A fix.", ""].freeze

  def initialize(name)
    super
    @older = ["## [0.1.0] - 2026-01-01", "", "### Added", "", "- A start."]
  end

  def test_finds_no_problem_in_an_earlier_release_below_the_recorded_one
    assert_nil problem("## [0.1.5] - 2026-01-05")
  end

  def test_finds_a_later_release_below_the_recorded_one
    assert_kind_of String, problem("## [0.3.0] - 2026-03-03")
  end

  def test_finds_a_heading_of_no_release_below_the_recorded_one
    assert_kind_of String, problem("## Notes")
  end

  private

  def problem(heading) = DatedEdit.new(@older, [*RECORDED, heading, "", *@older], "0.2.0").problem
end
