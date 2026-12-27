# frozen_string_literal: true

require "forwardable"
require "support/fake_commits"
require "support/fake_github"

class FakeProving
  extend Forwardable
  include FakeCommits

  # What GitHub holds beside what FakeGitHub does: each commit's message and
  # parents by its SHA, each run's jobs by its ID, the entries of the trees
  # that differ from the files each commit holds, and an error that the
  # jobs raise.
  Held = Data.define(:commits, :jobs, :entries, :error, :files)
  NOTHING = { commits: {}, jobs: {}, entries: {}, error: nil }.freeze

  def_delegators :@github, :requests, :file, :bytes, :tree, :tags, :ancestor?, :place, :in_history?, :release?

  def initialize(listings: [[]], **state)
    own = NOTHING.keys
    @github = FakeGitHub.new(**state.except(*own))
    @held = Held.new(**NOTHING, **state.slice(*own), files: state.fetch(:files, {}))
    # Each look at the runs gets the next listing, and the last one again.
    @listings = listings
  end

  def runs_of(workflow, commit)
    requests << [:runs_of, workflow, commit]
    @listings.size > 1 ? @listings.shift : @listings.first
  end

  def run_jobs(run)
    requests << [:run_jobs, run]
    @held.error&.then { raise it }
    @held.jobs.fetch(run)
  end
end
