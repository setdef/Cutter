# frozen_string_literal: true

require "cutter/past_commit"
require "cutter/version_authors"
require "support/known_texts"

class FakePast
  include KnownTexts

  def initialize(shas, texts = {}, messages = {})
    # What git shows of a branch's commits, oldest first, with each file's text
    # at each commit that changed it. Every commit is
    # the bot's, and one with a message of Cutter's is a version commit.
    @shas = shas
    @texts = texts
    @messages = messages
  end

  # A past in which nothing changed since the release.
  NONE = new([]).freeze

  def commits_by(_email) = @shas.drop(1).map { commit(it) }

  def change(path, commit)
    # The newest of the commits that gave the file its text, but for the first,
    # which is the release's.
    changed = upto(commit).drop(1).rfind { @texts.fetch(path, {}).key?(it) }
    changed&.then { commit(it) }
  end

  def text(path, commit)
    texts = @texts.fetch(path, {})
    upto(commit).reverse.filter_map { texts[it] }.first
  end

  def rewritten(_parent, commit) = @texts.select { |_, at| at.key?(commit) }.keys

  private

  def upto(sha) = @shas.take(@shas.index(sha).to_i + 1)

  def commit(sha)
    message = @messages.fetch(sha, "feat: change things")
    parents = upto(sha).last(2).take(1)
    Cutter::PastCommit.new(sha:, message:, parents:, email: Cutter::VersionAuthors::EMAIL)
  end
end
