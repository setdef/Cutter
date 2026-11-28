# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogTextTest < RecordTestCase
  CHANGELOG = "# Changelog\n\n## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n"
  RECORDED = "# Changelog\n\n## [Unreleased]\n\n#{SECTION}\n#{UNRELEASED_LINK}\n#{RELEASE_LINK}\n".freeze

  def test_writes_every_line_with_crlf_in_a_changelog_with_crlf
    assert_equal RECORDED.gsub("\n", "\r\n"), recorded(CHANGELOG.gsub("\n", "\r\n")).to_s
  end

  def test_keeps_a_byte_order_mark
    assert_equal "﻿#{RECORDED}", recorded("﻿#{CHANGELOG}").to_s
  end

  def test_reads_an_unreleased_heading_on_the_first_line_after_a_byte_order_mark
    assert_nil recorded("﻿## [Unreleased]\n").problem
  end

  def test_ends_without_a_newline_as_a_changelog_without_one_does
    assert_equal RECORDED.chomp, recorded(CHANGELOG.chomp).to_s
  end

  def test_says_when_there_is_no_unreleased_heading
    assert_equal "has no ## [Unreleased] heading", recorded("# Changelog\n\n#{RELEASED}").problem
  end

  def test_finds_nothing_wrong_with_an_unreleased_heading
    assert_nil recorded(CHANGELOG).problem
  end
end
