# frozen_string_literal: true

require "test_helper"
require "cutter/changes"
require "cutter/entry"
require "cutter/fix"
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

  def test_takes_a_fix_of_any_kind_unless_told_which_kinds
    line = Cutter::ReleaseLine.new("release/1.0", SHA, Cutter::Version::STABLE)

    assert_equal [true, true], [line.takes?(fix("Fixed")), line.takes?(fix("Security"))]
  end

  def test_takes_only_a_fix_of_a_kind_it_lives_for
    line = Cutter::ReleaseLine.new("release/1.0", SHA, Cutter::Version::STABLE, [:security])

    assert_equal [false, true, true],
                 [line.takes?(fix("Fixed")), line.takes?(fix("Security")), line.takes?(fix("Fixed", "Security"))]
  end

  private

  def fix(*headings)
    Cutter::Fix.new("1" * 40, Cutter::Changes.new(headings.map { Cutter::Entry.new(it, "Rounds #{it}.") }))
  end
end
