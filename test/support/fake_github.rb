# frozen_string_literal: true

require "cutter/job"
require "support/fake_repository"
require "support/step_environment"

# An in-memory GitHub for the tests of the code that decides. It holds one
# repository's tags and releases and one run's jobs and artifacts, and records
# each question it was asked and each release it published.
class FakeGitHub
  include FakeRepository

  Published = Data.define(:tag, :title, :notes, :assets)
  Started = Data.define(:workflow, :branch)
  # What GitHub holds, which a test sets and the fake only reads: besides the
  # run's jobs and artifacts, where each tag points, the commits of trunk,
  # oldest first, each tag's commit by its name, and each file's text by its
  # path and commit, an error that the run's jobs raise, and the IDs of each
  # tag's drafts.
  Held = Data.define(:jobs, :releases, :lightweight_tags, :artifacts, :tag_commits, :renames, :trunk, :tags, :files,
                     :error, :drafts)
  # What GitHub holds unless a test says otherwise, besides the jobs.
  EMPTY = { releases: [], lightweight_tags: [], artifacts: [], tag_commits: {}, renames: {}, trunk: [], tags: {},
            files: {}, error: nil, drafts: {} }.freeze
  # The commit every tag points at, unless a test says otherwise: the one the
  # run built.
  COMMIT = StepEnvironment::SHA

  # Reads each of the files `stored` maps a name to, and adds the contents
  # `last` maps names to.
  def self.contents(stored, last) = stored.transform_values { |path| File.binread(path) }.merge(last)

  attr_reader :requests

  def initialize(jobs: [], **state)
    @held = Held.new(jobs:, **EMPTY, **state)
    @requests = []
  end

  def published = @requests.grep(Published)

  # Nothing is wrong with this GitHub, and the question isn't a request.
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

  def start_workflow(workflow, branch)
    @requests << Started.new(workflow, branch)
  end

  # Reads each asset as it publishes it, as GitHub would, since the files
  # may be gone once the call returns. Stores each under the name a test
  # renamed it to, if one did, and yields the stored names, as GitHub's
  # answers give them, for the files to publish after them.
  def publish_release(tag:, page:, assets:)
    stored = assets.transform_keys { |name| stored_name(name) }
    last = yield(stored)
    @requests << Published.new(tag, page.title, page.notes, FakeGitHub.contents(stored, last))
  end

  private

  def stored_name(name) = @held.renames.fetch(name, name)
end
