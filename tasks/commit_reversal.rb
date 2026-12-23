# frozen_string_literal: true

require_relative "dated_sections"

class CommitReversal
  def initialize(history, commit, path)
    @history = history
    @commit = commit
    @path = path
  end

  def dated_lines = @commit.reverted.filter_map { reverted_text(it) }.map { DatedSections.new(it).lines }

  def unjudgeable? = @history.shallow? && @commit.reverted.any? { !@history.holds?("#{it}^") }

  private

  def reverted_text(sha)
    tree = @history.reverted(sha, @commit.onto)
    tree && @history.file_at(tree, @path)
  end
end
