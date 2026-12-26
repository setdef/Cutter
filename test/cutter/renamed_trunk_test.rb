# frozen_string_literal: true

require "test_helper"
require "cutter/trunk_release"
require "support/fake_github"
require "support/renamed_project"

class RenamedTrunkTest < Minitest::Test
  COMMIT = FakeGitHub::COMMIT
  PROJECT = RenamedProject::PROJECT
  PACKAGE = RenamedProject::PACKAGE

  def test_previews_the_named_branch_and_not_one_called_trunk
    assert_equal([true, true, false], %w[main release/1.0 trunk].map { RenamedProject.previewed.include?(it) })
  end

  def test_lists_the_named_branch_among_those_it_previews
    assert_equal "main or a release/X.Y branch", RenamedProject.previewed.to_s
  end

  def test_lists_the_named_branch_beside_the_packages_release_branches
    assert_equal "main, a release/X.Y branch, or invoice/release/X.Y",
                 RenamedProject.previewed("invoice/ CHANGELOG.md").to_s
  end

  def test_releases_a_tag_on_the_named_branch
    assert_equal "main", RenamedProject.branch(PROJECT.tag("v0.4.0"), "main").name
  end

  def test_releases_no_tag_on_another_branch_called_trunk
    assert_nil RenamedProject.branch(PROJECT.tag("v0.4.0"), "trunk").name
  end

  def test_says_which_branches_a_packages_tag_is_on_neither_of
    assert_equal "on neither main nor invoice/release/1.0", PACKAGE.tag("invoice/v1.0.1").off_branch
  end

  def test_says_that_a_packages_tag_is_not_on_the_named_branch
    assert PACKAGE.tag("invoice/v1.1.0").off_branch.start_with?("not on main, and Cutter")
  end

  def test_finds_the_newest_release_from_the_named_branch
    held = { tags: { "v1.1.0" => COMMIT }, releases: %w[v1.1.0] }
    found = %w[main trunk].map do |name|
      Cutter::TrunkRelease.new(FakeGitHub.new(**held, branches: { name => [COMMIT] }), PROJECT).newest&.tag.to_s
    end

    assert_equal ["v1.1.0", ""], found
  end
end
