# frozen_string_literal: true

require "test_helper"
require "tasks/dated_edit"

class DatedEditHeadingTest < Minitest::Test
  OLDER = ["## [0.1.0] - 2026-01-01", "", "### Added", "", "- A start."].freeze
  BODY = ["", "### Fixed", "", "- A fix.", ""].freeze

  def test_finds_a_record_whose_heading_only_starts_with_the_version
    assert_kind_of String, DatedEdit.new(OLDER, ["## [0.2.0]x - 2026-02-02", *BODY, *OLDER], "0.2.0").problem
  end

  def test_finds_a_record_whose_heading_matches_the_version_only_if_a_dot_is_any_character
    assert_kind_of String, DatedEdit.new(OLDER, ["## [0x2x0] - 2026-02-02", *BODY, *OLDER], "0.2.0").problem
  end
end
