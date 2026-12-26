# frozen_string_literal: true

require "test_helper"
require "cutter/recorded_tag"
require "cutter/stable_move"
require "support/renamed_project"
require "support/stable_move_test_case"

class RenamedStableTest < StableMoveTestCase
  PRODUCTION = { branches: { "production" => [RELEASED] } }.freeze

  def test_moves_the_named_branch_and_no_other
    move(**PRODUCTION, stable: "9" * 40)

    assert_equal([["production", TAGGED]], moved.map { [it.branch, it.commit] })
  end

  def test_says_what_it_moved_by_its_name
    move(**PRODUCTION)

    assert_equal "Moved production from 1a0b0c0 to 4f2a9c1, the commit of v1.1.0.\n", summary
  end

  def test_makes_the_named_branch_when_there_is_none
    move

    assert_equal "Created production at 4f2a9c1, the commit of v1.1.0.\n", summary
  end

  def test_moves_the_named_branch_with_the_apps_token
    move(**PRODUCTION, differing: true, app: true)

    assert_equal([["production", :app]], moved.map { [it.branch, it.token] })
  end

  def test_says_that_the_named_branch_stays_without_an_app
    move(**PRODUCTION, differing: true)

    assert_includes summary, "production stays at 1a0b0c0: GitHub refused the run's token a branch at 4f2a9c1"
  end

  def test_says_how_far_the_record_of_a_release_got_by_both_names
    said = ["", "## [1.1.0] - 2026-12-26\n"].map do |text|
      github = FakeGitHub.new(**StableRepository::HELD, files: { ["CHANGELOG.md", "main"] => text })
      released = Cutter::Tagged.new(RenamedProject::PROJECT.tag("v1.1.0"), TAGGED)
      Cutter::RecordedTag.of(github, released, RenamedProject::PROJECT).unfinished
    end

    assert_equal ["main's changelog has no ## [1.1.0] heading yet, so Cutter records the release",
                  "main's changelog records it, but production doesn't point at it, so Cutter moves production"], said
  end

  private

  def moving(name, report) = Cutter::StableMove.new(RenamedProject.stable(github, name), github, report)
end
