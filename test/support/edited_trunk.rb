# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "cutter/build_cop/commit"
require "cutter/changelog_edits"

class EditedTrunk
  # The commits on trunk after the commit 0, oldest first, each numbered
  # after the one before it, as GitHub lists them with the files each
  # changes.

  def self.documented(count) = new(Array.new(count) { ["CHANGELOG.md"] })

  def initialize(changes)
    @commits = changes.each_with_index.map { |_, at| EditedTrunk.commit(at + 1, at) }
    @files = changes.map { |paths| Cutter::BuildCop::ChangedFiles.new(paths) }
  end

  def self.commit(number, *parents)
    Cutter::BuildCop::Commit.new(sha: number.to_s, message: "", parents: parents.map(&:to_s))
  end

  def merge(parent, paths)
    # A commit whose first parent is `parent`, and whose second is trunk's
    # tip until then.
    tip = @commits.size
    @commits << EditedTrunk.commit(tip + 1, parent, tip)
    @files << Cutter::BuildCop::ChangedFiles.new(paths)
    self
  end

  def list(count)
    # Has GitHub list `count` files of the last commit.
    @files[-1] = Cutter::BuildCop::ChangedFiles.new(@files.last.paths, listed: count)
    self
  end

  def commits(_base, _tip) = @commits

  def changed_files(commit) = @files.fetch(commit.to_i - 1)

  def edits(path = "CHANGELOG.md")
    Cutter::ChangelogEdits.new(self, path, "0", @commits.size.to_s).map(&:sha)
  end
end
