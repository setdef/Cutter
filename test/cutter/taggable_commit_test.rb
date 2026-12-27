# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"
require "cutter/project"
require "cutter/run_line"
require "cutter/tag"
require "cutter/taggable_commit"
require "support/fake_github"
require "support/patch_repository"

class TaggableCommitTest < Minitest::Test
  TAGGED = PatchRepository::TAGGED

  # What NewChanges tells a TaggableCommit: which versions another commit has
  # a tag of.
  Taken = Data.define(:names) do
    def history = self

    def taken?(tag) = names.include?(tag.to_s)
  end

  def initialize(name)
    super
    @github = FakeGitHub.new(**PatchRepository::HELD)
  end

  def test_stops_a_tag_that_exists_already_before_asking_which_branch_the_commit_is_on
    problem = commit.problem(Cutter::Tag.new("v1.0.1"), Taken.new(["v1.0.1"]))

    assert_equal ["the tag v1.0.1 exists already", []], [problem, @github.requests]
  end

  def test_stops_a_commit_on_no_branch_the_tag_may_be_released_from
    assert_equal "it is on no branch Cutter releases from", commit.problem(Cutter::Tag.new("v1.1.0"), Taken.new([]))
  end

  def test_stops_a_package_tag_on_neither_trunk_nor_its_release_branch
    # The project's release/1.0 holds the commit, which is no branch of the package's.
    problem = commit.problem(Cutter::PackageTag.new("invoice/v1.0.1", "invoice/"), Taken.new([]))

    assert_equal "it is on neither trunk nor invoice/release/1.0", problem
  end

  def test_passes_a_package_patch_on_its_release_branch
    @github = FakeGitHub.new(**PatchRepository::HELD, branches: { "invoice/release/1.0" => [TAGGED] })

    assert_nil commit.problem(Cutter::PackageTag.new("invoice/v1.0.1", "invoice/"), Taken.new([]))
  end

  def test_passes_a_patch_on_the_release_branch_of_its_minor_version
    assert_nil commit.problem(Cutter::Tag.new("v1.0.2"), Taken.new([]))
  end

  private

  def commit
    line = Cutter::RunLine.new(Cutter::Project.new("CHANGELOG.md"), PatchRepository::BRANCH)
    Cutter::TaggableCommit.new(@github, TAGGED, line)
  end
end
