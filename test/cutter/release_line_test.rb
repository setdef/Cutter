# frozen_string_literal: true

require "test_helper"
require "cutter/release_line"
require "cutter/tag"
require "cutter/tagged"

class ReleaseLineTest < Minitest::Test
  SHA = "a" * 40

  def test_is_the_line_of_a_releases_minor_version_at_its_commit
    line = Cutter::ReleaseLine.of(Cutter::Tagged.new(Cutter::Tag.new("v1.4.2"), SHA), "invoice/")

    assert_equal "invoice/release/1.4 at aaaaaaa", "#{line} at #{line&.short}"
  end

  def test_is_no_line_of_a_release_before_the_first_stable_one
    assert_nil Cutter::ReleaseLine.of(Cutter::Tagged.new(Cutter::Tag.new("v0.4.2"), SHA), "")
  end

  def test_is_no_line_of_a_tag_with_no_version
    assert_nil Cutter::ReleaseLine.of(Cutter::Tagged.new(Cutter::Tag.new("nightly"), SHA), "")
  end
end
