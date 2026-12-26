# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintRefusedSettingsTest < LintTestCase
  def test_parses_nothing_of_a_file_over_the_size_limit_to_place_its_problem
    add(SETTINGS => "#{'#' * 524_288}\n[\n")

    assert_match(%r{\A\.config/cutter\.yml: it is over 512 KiB}, lint[1])
  end
end
