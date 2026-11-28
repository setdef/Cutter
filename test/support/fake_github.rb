# frozen_string_literal: true

require "cutter/job"
require "support/step_environment"

# An in-memory GitHub for the tests of the code that decides. It holds one
# repository's tags and releases and one run's jobs and artifacts, and records
# each question it was asked and each release it published.
class FakeGitHub
  Published = Data.define(:tag, :title, :assets)
  # What GitHub holds, which a test sets and the fake only reads.
  Held = Data.define(:jobs, :releases, :lightweight_tags, :artifacts, :tag_commits)
  # The commit every tag points at, unless a test says otherwise: the one the
  # run built.
  COMMIT = StepEnvironment::SHA

  attr_reader :requests

  def initialize(jobs: [], releases: [], lightweight_tags: [], artifacts: [], tag_commits: {})
    @held = Held.new(jobs:, releases:, lightweight_tags:, artifacts:, tag_commits:)
    @requests = []
  end

  def published = @requests.grep(Published)

  # Nothing is wrong with this GitHub, and the question isn't a request.
  def problem = nil

  def jobs
    @requests << :jobs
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

  # Reads each asset as it publishes it, as GitHub would, since the files
  # may be gone once the call returns.
  def publish_release(tag:, title:, assets:)
    @requests << Published.new(tag, title, assets.transform_values { |path| File.binread(path) })
  end
end
