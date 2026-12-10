# frozen_string_literal: true

require "test_helper"
require "support/declared_test_case"

class DeclaredReleaseTest < DeclaredTestCase
  def test_releases_the_first_build_of_a_version_with_no_tag
    @tags = {}
    @releases = []
    run_declared(tags: ["v4.1.0-1"])

    assert_equal [["v4.1.0-1"], ["v4.1.0-1"]], [created, github.published.map(&:tag)]
  end

  def test_releases_the_next_build_of_a_version_it_released
    run_declared

    assert_equal ["v4.1.0-2"], created
  end

  def test_releases_the_first_build_of_the_version_the_line_moved_to
    @pin = "4.1.1"
    run_declared(tags: ["v4.1.1-1"])

    assert_equal ["v4.1.1-1"], created
  end

  def test_gives_the_build_the_version_the_line_states_and_the_tag_apart
    run_declared

    assert_includes outputs, "version=4.1.0\n"
    assert_includes outputs, "tag=v4.1.0-2\n"
  end

  def test_releases_a_tenth_build_of_a_prerelease_after_its_ninth
    @pin = "4.1.0-dev"
    @tags = { "v4.1.0-dev-0000000009" => RELEASED }
    @releases = @tags.keys
    run_declared(tags: ["v4.1.0-dev-0000000010"])

    assert_equal ["v4.1.0-dev-0000000010"], created
  end

  def test_counts_builds_on_other_commits_and_not_its_own
    @tags = { "v4.1.0-1" => RELEASED, "v4.1.0-2" => SHA }
    run_declared

    assert_equal [["v4.1.0-2"], []], [github.published.map(&:tag), created]
  end

  def test_releases_nothing_without_a_new_entry
    @changelog = CHANGELOG
    run_declared

    assert_equal [[], "Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v4.1.0-1.\n"],
                 [created, summary]
  end

  def test_finds_no_version_file_and_writes_none
    @found = { "lib/rubies/version.rb" => %(module Rubies\n  VERSION = "4.1.0-1"\nend\n) }
    run_declared

    assert_equal ["v4.1.0-2"], created
  end
end
