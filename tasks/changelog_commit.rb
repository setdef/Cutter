# frozen_string_literal: true

require_relative "commit_reversal"
require_relative "dated_edit"
require_relative "dated_sections"
require_relative "logged_commit"

class ChangelogCommit
  PATH = "CHANGELOG.md"

  def initialize(history, revision)
    @history = history
    @commit = LoggedCommit.read(history, revision)
  end

  def problem
    before = DatedSections.new(parent_text)
    after = DatedSections.new(@history.file_at(@commit.sha, PATH))
    unreadable(before, after) || edit(before, after)
  end

  private

  def unreadable(*sections)
    reason = sections.filter_map(&:problem).first
    "#{@commit.label}: #{PATH} #{reason}, so its dated sections can't be told from the rest." if reason
  end

  def edit(before, after)
    problem = DatedEdit.new(before.lines, after.lines, @commit.recorded).problem
    "#{@commit.label} #{problem}" if problem && !reverts?(after)
  end

  def reverts?(after) = CommitReversal.new(@history, @commit, PATH).dated_lines.include?(after.lines)

  def parent_text = @commit.parent&.then { |sha| @history.file_at(sha, PATH) } || root_text

  def root_text
    # A commit with no parent is the first of a repository, which had no
    # changelog before it, or the oldest a shallow clone holds, which did.
    raise shallow_message if @history.shallow?

    ""
  end

  def shallow_message
    "Can't compare #{@commit.short} with its parent: this repository is shallow and lacks it. " \
      "A revert needs the commit it reverts and that commit's parent, which can lie anywhere behind it. " \
      "Check out with `fetch-depth: 0` in actions/checkout, or run `git fetch --unshallow`."
  end
end
