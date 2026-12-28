# frozen_string_literal: true

require "test_helper"
require "support/largest_settings"
require "support/lint_test_case"

class LintLargeSettingsTest < LintTestCase
  LARGEST = LargestSettings.ending("title: 3\n")

  def test_reads_the_whole_of_the_largest_file_at_the_root
    add(SETTINGS => LARGEST)

    assert_match(%r{\A\.config/cutter\.yml:2:1: title is not a string}, lint[1])
  end

  def test_reads_the_whole_of_the_largest_file_from_standard_input
    pipe(LARGEST)

    assert_match(/\A\(standard input\):2:1: title is not a string/, lint("--config", "-")[1])
  end
end
