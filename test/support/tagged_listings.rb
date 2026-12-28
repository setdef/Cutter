# frozen_string_literal: true

require "cutter/changelog_file"
require "cutter/counted_tag"
require "cutter/new_changes"
require "cutter/project"
require "support/fake_github"
require "support/step_environment"

# A trunk with a tag of each of the first of VERSIONS, which lists its part of
# `listed` under Unreleased, and then the run's commit, which lists
# `at_commit`. GitHub has `releases`.
TaggedListings = Data.define(:listed, :at_commit, :releases) do
  def initialize(listed:, at_commit: "", releases: ["v1.0.0"]) = super

  def counted_tag
    faked = github
    news = Cutter::ProjectNews.new(faked, Cutter::Project.new("CHANGELOG.md")).at(StepEnvironment::SHA)
    changelog = Cutter::ChangelogFile.new(faked, "CHANGELOG.md", StepEnvironment::SHA)
    Cutter::CountedTag.new(changelog, news.history).find&.tag&.to_s
  end

  private

  def github
    tags = versions.map { "v#{it}" }.zip(commits).to_h
    FakeGitHub.new(trunk: all, tags:, releases:, files:, changed: all.to_h { [it, ["CHANGELOG.md", "lib/invoice.rb"]] })
  end

  def versions = %w[1.0.0 2.0.0 2.1.0].take(listed.size)

  def commits = versions.map { it.delete(".").ljust(40, "a") }

  def all = [*commits, StepEnvironment::SHA]

  def files
    all.zip([*listed, at_commit]).to_h do |commit, entries|
      [["CHANGELOG.md", commit], "## [Unreleased]\n\n#{entries}"]
    end
  end
end
