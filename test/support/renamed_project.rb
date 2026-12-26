# frozen_string_literal: true

require "cutter/branch_names"
require "cutter/package"
require "cutter/packages"
require "cutter/previewed_branches"
require "cutter/project"
require "cutter/release_branch"
require "cutter/tag_form"
require "support/fake_github"
require "support/stable_repository"

module RenamedProject
  # A project whose mainline branch is `main`, and whose branch for the
  # newest stable release is `production`.
  NAMES = Cutter::BranchNames.new(trunk: "main", stable: "production")
  FORM = Cutter::TagForm.new(branches: NAMES)
  PROJECT = Cutter::Project.new("CHANGELOG.md", Cutter::ProjectFiles.new, FORM)
  PACKAGE = Cutter::Package.new("invoice/", "CHANGELOG.md", Cutter::ProjectFiles.new, FORM)
  # What a run asks of its settings to tell which branches it previews.
  Settings = Data.define(:packages, :branches)

  def self.previewed(packages = "")
    Cutter::PreviewedBranches.new(Settings.new(Cutter::Packages.read(packages, "CHANGELOG.md"), NAMES))
  end

  def self.branch(tag, name)
    # Where a tag of the run's commit is released from, with the commit on
    # the branch `name` alone.
    commit = FakeGitHub::COMMIT
    Cutter::ReleaseBranch.new(FakeGitHub.new(branches: { name => [commit] }), tag, commit)
  end

  def self.stable(github, name = "v1.1.0") = StableRepository.stable(github, name, PROJECT)
end
