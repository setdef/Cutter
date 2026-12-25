# frozen_string_literal: true

require "cutter/earlier_records"
require "cutter/project"
require "cutter/project_release"
require "cutter/tagged"
require "support/fake_github"

module UnrecordedLine
  # release/1.0, which is cut at v1.0.0, in a project that released v0.9.0,
  # v1.0.0, and v1.0.1 before it recorded any of them, and v0.8.0 before that.
  # v1.0.2 is the release that the branch records.
  TAGS = %w[v0.8.0 v0.9.0 v1.0.0 v1.0.1 v1.0.2].zip(%w[8 9 a b c].map { it * 40 }).to_h.freeze
  ENTRIES = ["- A start.", "- A feature.", "- A fix.", "- Another fix."].freeze
  # Each tagged commit's changelog still lists under Unreleased what the
  # releases before it listed. v0.8.0's lists nothing.
  CHANGELOGS = TAGS.values.each_with_index.to_h do |commit, index|
    [["CHANGELOG.md", commit], "## [Unreleased]\n\n### Added\n\n#{ENTRIES.take(index).join("\n")}\n"]
  end.freeze
  # It reads the tags of its pre-releases too.
  PROJECT = Cutter::Project.new("CHANGELOG.md", Cutter::UndeclaredFiles.new, Cutter::PrereleaseForm.new)

  def self.holding(tags = TAGS)
    FakeGitHub.new(trunk: TAGS.values, tags:, releases: tags.keys - ["v1.0.2"], files: CHANGELOGS)
  end

  def self.before_the_newest(github)
    release = Cutter::ProjectRelease.new(PROJECT, Cutter::Tagged.new(PROJECT.tag("v1.0.2"), TAGS.fetch("v1.0.2")))
    Cutter::EarlierRecords.new(github, release, "https://github.com/acme/invoice")
  end
end
