# frozen_string_literal: true

require "test_helper"
require "cutter/package_tag"
require "cutter/release_branch"
require "support/fake_github"
require "support/patch_repository"

class ReleaseBranchPackageTest < Minitest::Test
  TAGGED = PatchRepository::TAGGED

  def initialize(name)
    super
    @github = FakeGitHub.new(**PatchRepository::HELD, branches: { "invoice/release/1.0" => [TAGGED] })
  end

  def test_finds_a_patch_on_the_release_branch_after_the_packages_prefix
    found = branch("invoice/v1.0.1")

    assert_equal ["invoice/release/1.0", nil], [found.name, found.problem]
  end

  def test_stops_a_patch_on_the_release_branch_of_no_prefix
    @github = FakeGitHub.new(**PatchRepository::HELD)

    assert_equal "invoice/v1.0.1 points at 4f2a9c1, which is on neither trunk nor invoice/release/1.0",
                 branch("invoice/v1.0.1").problem
  end

  def test_takes_trunk_for_a_commit_on_trunk_and_the_release_branch
    @github = FakeGitHub.new(**PatchRepository::HELD, trunk: [TAGGED], branches: { "invoice/release/1.0" => [TAGGED] })

    assert_equal "trunk", branch("invoice/v1.0.1").name
    assert_equal [:on_branch?], @github.requests
  end

  private

  def branch(tag) = Cutter::ReleaseBranch.new(@github, Cutter::PackageTag.new(tag, "invoice/"), TAGGED)
end
