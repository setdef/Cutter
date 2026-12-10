# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"
require "cutter/tag_form"

class ReleasePrereleaseTest < ReleaseTestCase
  def initialize(name)
    super
    # A project that releases prerelease versions names tags that may have a
    # prerelease part.
    @form = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)
  end

  def test_marks_the_release_of_a_version_with_a_prerelease_part_as_a_prerelease
    publish("v0.4.0-alpha.1")

    assert_equal [true], github.published.map(&:prerelease)
  end

  def test_marks_no_release_of_a_version_without_a_prerelease_part
    publish("v0.4.0")

    assert_equal [false], github.published.map(&:prerelease)
  end

  def test_marks_no_prerelease_when_the_project_turns_the_mark_off
    @marks_prereleases = false
    publish("v0.4.0-alpha.1")

    assert_equal [false], github.published.map(&:prerelease)
  end
end
