# frozen_string_literal: true

require "cutter/changelog_file"
require "support/fake_github"

class EntriesSinceTestCase < Minitest::Test
  def initialize(name)
    super
    # The texts of the entries at a release's commit and at each commit after
    # it, and the files each of them changes.
    @texts = []
    @changed = []
  end

  private

  def release(*texts) = commit(texts, "lib/invoice.rb")

  def code(*texts) = commit(texts, "lib/invoice.rb")

  def documentation(*texts) = commit(texts, "README.md")

  def commit(texts, path)
    @texts << texts
    @changed << ["CHANGELOG.md", path]
  end

  def told_apart(github = trunk)
    # The texts of the entries that are new at the last commit, and of the
    # release's.
    last, first = [@texts.size - 1, 0].map { Cutter::ChangelogFile.new(github, "CHANGELOG.md", it.to_s) }
    since = last.since(first)
    [since.fresh, since.released].map { |changes| changes.map(&:text) }
  end

  def asked
    github = trunk
    told_apart(github)
    github.requests
  end

  def trunk
    commits = @texts.each_index.map(&:to_s)
    files = commits.zip(@texts).to_h { |commit, texts| [["CHANGELOG.md", commit], changelog(texts)] }
    FakeGitHub.new(trunk: commits, files:, changed: commits.zip(@changed).to_h)
  end

  def changelog(texts) = ["## [Unreleased]\n\n### Changed\n", *texts.map { "- #{it}" }].join("\n")
end
