# frozen_string_literal: true

require "cutter/changelog_file"
require "support/fake_github"

class ListedRelease < Data.define(:tagged, :trunk, :changed)
  # The entries a release's tagged commit listed in the changelog `tagged`,
  # every one of them new, and trunk's changelog `trunk` at the one commit
  # after it, which changes the files at `changed`.
  TAGGED = "a" * 40
  TIP = "b" * 40
  COMMITS = [TAGGED, TIP].freeze

  def changes = changelog.changes

  def matched(...) = changelog.matched(...)

  private

  def changelog = Cutter::ChangelogFile.new(github, "CHANGELOG.md", commits.first)

  def github
    files = commits.zip([tagged, trunk]).to_h { |commit, text| [["CHANGELOG.md", commit], text] }
    FakeGitHub.new(trunk: commits, files:, changed: { commits.last => changed })
  end

  def commits = self.class::COMMITS
end
