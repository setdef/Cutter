# frozen_string_literal: true

require "cutter/build_cop/changed_files"

class HeldCI < Data.define(:runs, :jobs, :trunk, :files, :error, :branches, :pushes, :app)
  # What GitHub holds, which a test sets and FakeCI only reads: the CI runs of
  # each branch, newest first, each run's red jobs by its ID, trunk's commits,
  # oldest first, the files each commit changes, by its SHA, an error that the
  # list of runs raises, the names of the branches that start with `bisect/`,
  # the runs of each branch of another workflow, by its file name, such as
  # `per-push.yml`, and whether the build cop has a GitHub App.
  NOTHING = { runs: {}, jobs: {}, trunk: [], files: {}, error: nil, branches: [], pushes: {}, app: false }.freeze

  def changed(commit) = Cutter::BuildCop::ChangedFiles.new(files.fetch(commit, []))
end
