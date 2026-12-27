# frozen_string_literal: true

require "test_helper"
require "cutter/release_branch"
require "cutter/tag"
require "support/fake_github"
require "support/patch_repository"

class ReleaseBranchTest < Minitest::Test
  TAGGED = PatchRepository::TAGGED

  def initialize(name)
    super
    @github = FakeGitHub.new(**PatchRepository::HELD)
  end

  def test_finds_a_patch_on_the_release_branch_of_its_minor_version
    found = branch("v1.0.1")

    assert_equal ["release/1.0", nil], [found.name, found.problem]
  end

  def test_takes_trunk_for_a_commit_on_trunk_and_a_release_branch
    @github = FakeGitHub.new(**PatchRepository::HELD, trunk: [TAGGED])

    assert_equal "trunk", branch("v1.0.1").name
    assert_equal [:on_branch?], @github.requests
  end

  def test_takes_a_patch_for_one_of_its_line_on_a_commit_that_trunk_has_too
    @github = FakeGitHub.new(**PatchRepository::HELD, trunk: [TAGGED])

    assert_predicate branch("v1.0.1"), :line?
  end

  def test_takes_no_patch_for_one_of_a_line_that_lacks_its_commit
    @github = FakeGitHub.new(trunk: [TAGGED])

    refute_predicate branch("v1.0.1"), :line?
  end

  def test_takes_a_minor_release_for_none_of_a_line_and_asks_nothing
    refute_predicate branch("v1.1.0"), :line?
    assert_empty @github.requests
  end

  def test_stops_a_minor_release_on_a_release_branch
    assert_equal "v1.1.0 points at 4f2a9c1, which is on no branch Cutter releases from", on("release/1.1", "v1.1.0")
  end

  def test_finds_a_patch_before_1_0_0_on_the_release_branch_of_its_minor_version
    assert_nil on("release/0.4", "v0.4.1")
  end

  def test_stops_a_patch_on_the_release_branch_of_another_minor_version
    assert_nil branch("v1.1.1").name
  end

  def test_asks_only_about_trunk_for_a_tag_that_names_no_version
    branch("nightly").name

    assert_equal [:on_branch?], @github.requests
  end

  def test_asks_github_once_for_the_name_and_the_problem
    found = branch("v1.0.1")
    found.problem
    found.name

    assert_equal %i[on_branch? on_branch? branch_commit], @github.requests
  end

  def test_stops_a_patch_on_its_release_branch_when_there_is_no_mainline_branch_to_record_it_on
    @github = FakeGitHub.new(branches: { "release/1.0" => [TAGGED] })

    assert_equal "GitHub has no branch trunk, which Cutter takes for your mainline branch, so Cutter releases " \
                 "nothing: give that branch's name as trunk in .config/cutter.yml, such as trunk: main",
                 branch("v1.0.1").problem
  end

  private

  def branch(tag) = Cutter::ReleaseBranch.new(@github, Cutter::Tag.new(tag), TAGGED)

  def on(name, tag)
    @github = FakeGitHub.new(**PatchRepository::HELD, branches: { name => [TAGGED] })
    branch(tag).problem
  end
end
