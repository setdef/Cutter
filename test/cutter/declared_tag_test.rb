# frozen_string_literal: true

require "test_helper"
require "support/declared_test_case"

class DeclaredTagTest < DeclaredTestCase
  def test_releases_a_pushed_tag_of_the_next_build
    assert_equal [0, ["v4.1.0-2"]], [run_tag("v4.1.0-2"), github.published.map(&:tag)]
  end

  def test_stops_a_pushed_tag_that_isnt_the_next_build_and_names_the_tag_it_would_make
    run_tag("v4.1.0-3")

    assert_equal [[], "::error::runtime/sources.yml at 4f2a9c1 states 4.1.0, whose next build Cutter would tag " \
                      "v4.1.0-2, not v4.1.0-3\n"], [github.published, annotations]
  end

  def test_stops_a_pushed_tag_whose_changelog_lists_a_breaking_entry
    @changelog = "#{CHANGELOG}\n### Removed\n\n- The build for 32-bit Windows.\n"
    run_tag("v4.1.0-2")

    assert_includes annotations, "releases nothing as v4.1.0-2\n"
  end

  def test_stops_a_pushed_tag_whose_line_cant_be_read
    @pin = "4.1"
    run_tag("v4.1.0-2")

    assert_equal "::error::runtime/sources.yml at 4f2a9c1 states 4.1, which is no version such as 4.1.0 or " \
                 "4.1.0-dev\n", annotations
  end

  def test_stops_a_pushed_tag_of_no_build_and_says_what_a_build_is
    run_tag("v4.1.0")

    assert_equal "::error::v4.1.0 is not v plus a version such as v0.4.0-1\n", annotations
  end

  private

  def run_tag(name)
    @github = FakeGitHub.new(**HELD, tags: @tags.merge(name => SHA), releases: @releases, files:, jobs: PASSED)
    run_with("GITHUB_REF_NAME" => name)
  end
end
