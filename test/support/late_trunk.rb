# frozen_string_literal: true

require "support/fake_github"
require "support/sectioned_changelog"

class LateTrunk
  # Trunk of acme/invoice after v0.3.2's commit, `before`: each commit is
  # numbered from 0, and changes the changelog and one other file.
  PATH = "CHANGELOG.md"

  def initialize
    @texts = []
    @changed = []
    @tags = { "v0.3.2" => "before", "v0.4.0" => "0" }
  end

  def commit(path, unreleased, dated)
    @texts << SectionedChangelog.new(unreleased, dated).to_s
    @changed << [PATH, path]
  end

  def tag(name) = @tags[name] = tip

  def untagged = @tags.clear

  def rewrite = @texts[-1] = yield(@texts.last)

  def tip = (@texts.size - 1).to_s

  def github
    files = commits.zip(@texts).to_h { |commit, text| [[PATH, commit], text] }
    FakeGitHub.new(trunk: ["before", *commits], tags: @tags, releases: @tags.keys, files:,
                   changed: commits.zip(@changed).to_h)
  end

  private

  def commits = @texts.each_index.map(&:to_s)
end
