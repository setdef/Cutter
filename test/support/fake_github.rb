# frozen_string_literal: true

require "cutter/job"
require "support/fake_repository"
require "support/fake_stable"
require "support/step_environment"

class FakeGitHub
  include FakeRepository
  include FakeStable

  Published = Data.define(:tag, :title, :notes, :assets)
  Started = Data.define(:workflow, :branch)
  # An annotated tag the fake was asked to create, and the token asked to.
  Created = Data.define(:tag, :commit, :message, :token)
  # What GitHub holds, which a test sets and the fake only reads: besides the
  # run's jobs and artifacts, where each tag points, the commits of trunk,
  # oldest first, the commits of each other branch by its name, each tag's
  # commit by its name, and each file's text by its path and commit, an
  # error that the run's jobs raise, the IDs of each tag's drafts, and what
  # FakeStable reads.
  Held = Data.define(:jobs, :releases, :lightweight_tags, :artifacts, :tag_commits, :renames, :trunk, :branches, :tags,
                     :files, :error, :drafts, :stable, :differing, :app)
  # What GitHub holds unless a test says otherwise, besides the jobs.
  EMPTY = { releases: [], lightweight_tags: [], artifacts: [], tag_commits: {}, renames: {}, trunk: [], branches: {},
            tags: {}, files: {}, error: nil, drafts: {}, stable: nil, differing: false, app: nil }.freeze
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

  def create_tag(tag, commit, message) = @requests << Created.new(tag, commit, message, :run)

  def create_tag_with_app(tag, commit, message)
    @requests << :minted
    @requests << Created.new(tag, commit, message, :app)
  end

  def created = @requests.grep(Created)

  def start_workflow(workflow, branch)
    @requests << Started.new(workflow, branch)
  end

  def publish_release(tag:, page:, assets:)
    stored = assets.transform_keys { |name| stored_name(name) }
    last = yield(stored)
    # Each asset is read as it is published, as GitHub would, since the files
    # may be gone once the call returns.
    @requests << Published.new(tag, page.title, page.notes, FakeGitHub.contents(stored, last))
  end

  private

  def stored_name(name) = @held.renames.fetch(name, name)
end
