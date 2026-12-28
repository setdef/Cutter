# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintSettingsPlaceKeysTest < LintTestCase
  def test_gives_the_last_of_a_key_given_twice_since_its_value_is_the_one_read
    add(SETTINGS => "trunk: 1\nrecord-command: x\ntrunk: 2\n")

    assert_match(%r{\A\.config/cutter\.yml:3:1: trunk is not a string}, lint[1])
  end

  def test_finds_a_key_written_in_quotes
    add(SETTINGS => "\"trunk\": 3\n")

    assert_match(%r{\A\.config/cutter\.yml:1:1: }, lint[1])
  end

  def test_finds_a_key_in_a_flow_mapping_and_a_flow_list
    add(SETTINGS => "{backports: {fixed: [{newest-minors: 1}, {x: 1}]}}\n")

    assert_match(%r{\A\.config/cutter\.yml:1:43: backports\.fixed\[1\]\.x }, lint[1])
  end

  def test_gives_the_key_that_is_no_setting
    add(SETTINGS => "trunk: Invoice\ntrukn: Receipt\n")

    assert_match(%r{\A\.config/cutter\.yml:2:1: trukn is not a setting}, lint[1])
  end

  def test_gives_no_place_for_a_file_of_no_document
    add(SETTINGS => "")

    assert_equal ".config/cutter.yml: it is not a mapping", lint[1].lines.first.chomp
  end

  def test_gives_no_place_for_a_file_psych_refuses_beyond_its_syntax
    add(SETTINGS => "a: &x 1\nb: *x\n")

    assert_match(%r{\A\.config/cutter\.yml: Psych, }, lint[1])
  end
end
