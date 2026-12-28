# frozen_string_literal: true

require "cutter/job"
require "support/fake_allowance"
require "support/fake_commits"
require "support/fake_history"
require "support/fake_repository"
require "support/fake_stable"
require "support/fake_tags"
require "support/published_release"
require "support/step_environment"

class FakeGitHub
  include FakeAllowance
  include FakeCommits
  include FakeHistory
  include FakeRepository
  include FakeStable
  include FakeTags

  Published = PublishedRelease
  Started = Data.define(:workflow, :branch)

  # What GitHub holds, which a test sets and the fake only reads: besides the
  # run's jobs and artifacts, where each tag points, the commits of trunk,
  # oldest first, the commits of each other branch by its name, each tag's
  # commit by its name, and each file's text by its path and commit, an
  # error that the run's jobs raise, the paths each commit changes, by its
  # SHA, the IDs of each tag's drafts, what FakeStable reads, and the
  # runs of each commit and the message of each, by its SHA, and the parent
  # of each version commit that no branch holds, by its SHA, and what
  # FakeCommits reads.
  Held = Data.define(:jobs, :releases, :lightweight_tags, :artifacts, :tag_commits, :renames, :trunk, :branches, :tags,
                     :files, :changed, :error, :drafts, :stable, :differing, :app,
                     :runs, :messages, :beside, :commits, :entries, :verdicts)
  # What GitHub holds unless a test says otherwise, besides the jobs.
  EMPTY = { releases: [], lightweight_tags: [], artifacts: [], tag_commits: {}, renames: {}, trunk: [], branches: {},
            tags: {}, files: {}, changed: {}, error: nil, drafts: {}, stable: nil, differing: false, app: nil,
            runs: {}, messages: {}, beside: {}, commits: {}, entries: {}, verdicts: {} }.freeze
  # The commit every tag points at, unless a test says otherwise: the one the
  # run built.
  COMMIT = StepEnvironment::SHA

  def self.contents(stored, last) = stored.transform_values { |path| File.binread(path) }.merge(last)

  attr_reader :requests

  def initialize(jobs: [], **state)
    @held = Held.new(jobs:, **EMPTY, **state)
    @requests = []
  end

  def published = @requests.grep(Published)

  def problem = nil

  def jobs
    @requests << :jobs
    @held.error&.then { raise it }
    @held.jobs
  end

  def release?(tag)
    @requests << :release?
    @held.releases.include?(tag)
  end

  def annotated_tag?(tag)
    @requests << :annotated_tag?
    !@held.lightweight_tags.include?(tag)
  end

  def tag_commit(tag)
    @requests << :tag_commit
    @held.tag_commits.fetch(tag, COMMIT)
  end

  def artifact_uploaded?(name)
    @requests << :artifact_uploaded?
    @held.artifacts.include?(name)
  end

  def discard_drafts(tag)
    @requests << :discard_drafts
    @held.drafts.fetch(tag, [])
  end

  def runs_of(_workflow, commit)
    @requests << :runs_of
    @held.runs.fetch(commit, [])
  end

  def verdict_on(_workflow, branch)
    @requests << :verdict_on
    @held.verdicts[branch]
  end

  def start_workflow(workflow, branch)
    @requests << Started.new(workflow, branch)
  end

  def app_credentials
    # The App's token stands for itself, so a test can tell what used it.
    :app
  end

  def publish_release(tag:, page:, assets:)
    stored = assets.transform_keys { |name| stored_name(name) }
    last = yield(stored)
    # Each asset is read as it is published, as GitHub would, since the files
    # may be gone once the call returns.
    @requests << Published.new(tag, page, FakeGitHub.contents(stored, last))
  end

  private

  def stored_name(name) = @held.renames.fetch(name, name)
end
