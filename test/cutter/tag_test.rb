# frozen_string_literal: true

require "test_helper"
require "cutter/tag"

class TagTest < Minitest::Test
  def test_has_the_version_of_a_tag_named_v_plus_a_version
    tag = Cutter::Tag.new("v0.4.0")

    assert_nil tag.problem
    assert_equal "0.4.0", tag.version.to_s
  end

  def test_states_its_version_and_nothing_for_a_name_that_is_no_version
    assert_equal ["0.4.0", nil], [Cutter::Tag.new("v0.4.0").stated.to_s, Cutter::Tag.new("v0.4").stated]
  end

  def test_takes_numbers_of_more_than_one_digit
    assert_nil Cutter::Tag.new("v10.20.300").problem
  end

  def test_stops_a_tag_with_two_numbers
    assert_equal "v0.4 is not v plus a version such as v0.4.0", Cutter::Tag.new("v0.4").problem
  end

  def test_stops_a_tag_without_its_v
    assert_equal "0.4.0 is not v plus a version such as v0.4.0", Cutter::Tag.new("0.4.0").problem
  end

  def test_stops_a_tag_with_a_prerelease_or_a_line_after_it
    refute_nil Cutter::Tag.new("v0.4.0-rc.1").problem
    refute_nil Cutter::Tag.new("v0.4.0\nv0.4.0").problem
  end

  def test_stops_a_tag_with_something_before_its_v
    assert_equal "xv0.4.0 is not v plus a version such as v0.4.0", Cutter::Tag.new("xv0.4.0").problem
    refute_nil Cutter::Tag.new("a\nv0.4.0").problem
  end

  def test_stops_a_tag_with_a_zero_before_a_number
    # Semantic Versioning forbids it, so v01.2.3 is no version of 1.2.3.
    assert_equal "v01.2.3 is not v plus a version such as v0.4.0", Cutter::Tag.new("v01.2.3").problem
    assert_nil Cutter::Tag.new("v0.0.0").problem
  end

  def test_reads_as_its_name
    assert_equal "v0.4.0", Cutter::Tag.new("v0.4.0").to_s
  end
end
