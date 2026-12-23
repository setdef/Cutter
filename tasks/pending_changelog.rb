# frozen_string_literal: true

require_relative "changelog_commit"
require_relative "pending_commit"

class PendingChangelog
  PATH = ChangelogCommit::PATH

  def initialize(history, directory)
    @history = history
    @file = File.join(directory, PATH)
  end

  def commits
    committed = @history.file_at("HEAD", PATH)
    edits.filter_map { |edit, text| commit(edit, text) if text && text != committed }
  end

  private

  def edits
    # A commit takes the index, but `git commit -a` or `git add` first takes the
    # file, so each can hold what the other does not.
    staged = staged_text
    unstaged = File.file?(@file) ? File.read(@file) : ""
    { "the staged edit" => staged, "the unstaged edit" => (unstaged unless unstaged == staged) }
  end

  def staged_text
    stages = @history.run("ls-files", "--stage", "--", PATH).lines.map { it.split.fetch(2) }
    return "" if stages.empty?

    @history.run("cat-file", "blob", ":#{PATH}") if stages == ["0"]
  end

  def commit(edit, text) = ChangelogCommit.new(@history, PendingCommit.new(edit, message), text)

  def message
    # What git has prepared, as after `git revert --no-commit`, which names what
    # the edit reverts.
    file = @history.run("rev-parse", "--path-format=absolute", "--git-path", "MERGE_MSG").chomp
    File.file?(file) ? File.read(file) : ""
  end
end
