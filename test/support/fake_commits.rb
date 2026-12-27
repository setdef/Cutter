# frozen_string_literal: true

require "cutter/commit_object"
require "cutter/tree_entry"
require "support/canned_files"

module FakeCommits
  # What `@held` holds: each commit's message and parents by its SHA in
  # `commits`, and in `entries` the entries of the trees that differ from the
  # files each commit has in `files`.

  def commit(sha)
    requests << :commit
    message, parents = @held.commits.fetch(sha)
    Cutter::CommitObject.new(sha, message, parents)
  end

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
