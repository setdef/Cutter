# frozen_string_literal: true

require "test_helper"
require "cutter/version_line"

class VersionLineTest < Minitest::Test
  GEM = Cutter::VersionLine.new(before: 'VERSION = "', after: '"')
  PLAIN = Cutter::VersionLine.new(before: "", after: "")

  def test_states_the_version_between_the_text_before_and_after_it
    assert_equal "0.3.2", GEM.stated(%(module Invoice\n  VERSION = "0.3.2"\nend\n))
  end

  def test_takes_a_version_alone_on_its_line_when_both_texts_are_empty
    assert_equal "0.4.0", PLAIN.stated("v1\n0.4.0\n")
  end

  def test_takes_the_version_from_the_start_of_a_line_when_the_text_before_is_empty
    marked = Cutter::VersionLine.new(before: "", after: " # version")

    assert_equal "0.4.0", marked.stated(%(v0.3.0 # version\n0.4.0 # version\n))
  end

  def test_takes_a_value_of_its_own_in_place_of_a_version
    name = Cutter::VersionLine.new(below: "[package]", before: 'name = "', after: '"', value: /\A[a-z-]+\z/)

    assert_equal "invoice-cli", name.stated(%([package]\nname = "invoice-cli"\nversion = "0.3.2"\n))
  end

  def test_takes_a_line_only_with_a_version_between_the_texts
    assert_equal "0.3.2", GEM.stated(%(VERSION = "\#{MAJOR}"\nVERSION = ""\nVERSION = "0.3.2"\n))
  end

  def test_takes_a_later_place_on_a_line_whose_first_holds_no_version
    assert_equal "1.0.0.pre", GEM.stated(%(X = "VERSION = "; VERSION = "1.0.0.pre"\n))
  end

  def test_takes_no_text_past_the_line_for_the_version
    assert_nil GEM.stated(%(VERSION = "0.3.2\n"\n))
  end

  def test_takes_no_text_longer_than_a_version_could_be
    assert_nil GEM.stated(%(VERSION = "#{'1' * 257}"\n))
  end

  def test_takes_no_line_longer_than_a_version_could_be_when_the_text_after_is_empty
    assert_nil PLAIN.stated("#{'1' * 257}\n")
  end
end
