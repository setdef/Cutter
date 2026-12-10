# frozen_string_literal: true

require "test_helper"
require "support/declared_test_case"

class DeclaredHoldsTest < DeclaredTestCase
  BREAKING = "#{CHANGELOG}\n### Removed\n\n- The build for 32-bit Windows.\n".freeze

  def test_releases_nothing_for_a_breaking_entry_and_says_which
    @changelog = BREAKING
    run_declared

    assert_released_nothing_and_notes("CHANGELOG.md at 4f2a9c1 lists the breaking entry \"The build for 32-bit " \
                                      "Windows.\" under ### Removed, and a build number can't raise the major " \
                                      "number of the version runtime/sources.yml at 4f2a9c1 states, so Cutter " \
                                      "releases nothing as v4.1.0-2")
  end

  def test_files_the_releases_issue_for_a_breaking_entry
    @changelog = "#{CHANGELOG}\n### Changed\n\n- **Breaking:** Ruby is built without libffi.\n"

    assert_equal [0, ["Cutter can't finish the release of `v4.1.0-2`"]], [run_declared(ISSUES), filed_titles]
  end

  def test_warns_that_it_cant_tell_the_version_of_a_line_it_cant_find
    @pin = nil
    run_declared

    message = "runtime/sources.yml at 4f2a9c1 is not a file; put the version-from setting right"

    assert_equal [[], "::warning::#{message}\n"], [created, annotations]
    assert_includes summary, "Cutter can't tell what 4f2a9c1 would release as: #{message}\n"
  end

  def test_makes_tags_without_the_v
    @settings = "#{SETTINGS}tags-without-v: true\n"
    @tags = { "4.1.0-1" => RELEASED }
    @releases = @tags.keys
    run_declared(tags: ["4.1.0-2"])

    assert_equal ["4.1.0-2"], created
  end
end
