# frozen_string_literal: true

require "cutter/commit_object"
require "cutter/tree_entry"
require "support/canned_files"

# A commit that GitHub was asked to make: its parent, its message, and each
# file's mode and bytes by its path.
MadeCommit = Data.define(:parent, :message, :files)

module FakeCommits
  # What `@held` holds: each commit's message and parents by its SHA in
  # `commits`, and in `entries` the entries of the trees that differ from the
  # files each commit has in `files`.

  def commit(sha)
    requests << :commit
    message, parents = @held.commits.fetch(sha)
    Cutter::CommitObject.new(sha, message, parents)
  end

  def create_commit(parent, message, files)
    requests << MadeCommit.new(parent, message, files)
    "7c6b5a4#{'0' * 33}"
  end

  def cut = requests.grep(MadeCommit)

  def entries(commit)
    requests << :entries
    @held.entries.fetch(commit) { files_of(commit) }
  end

  private

  def files_of(commit)
    held = @held.files.select { |(_, sha), _| sha == commit }
    held.to_h { |(path, _), text| [path, Cutter::TreeEntry.new("100644", "blob", CannedFiles.blob(text))] }
  end
end
