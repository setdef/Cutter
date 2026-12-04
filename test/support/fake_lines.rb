# frozen_string_literal: true

require "cutter/build_cop/commit"
require "support/fake_line_repository"

class FakeLines
  # What a run's carry step asks of GitHub besides the lines: the tags and
  # their releases, trunk's commits, the run's jobs, and each branch.
  include FakeLineRepository

  Started = Data.define(:workflow, :branch)

  # What GitHub holds for the release lines, which a test sets: each line's
  # tip by its branch, each verdict by its branch, or by its commit, which
  # comes first, the line's own
  # commits by its branch, oldest first, whether a line lacks the release's
  # commits, whether the workflow files differ, the App if any, an error that
  # each request for a line's commits, and each start of a workflow, raises,
  # each tag's commit by its name, the tags GitHub has a published release
  # of, trunk's commits, the run's jobs, and each other branch's tip.
  # An error that each creation of a branch raises, `refuses`, and the commit
  # of a branch that a person cut just before it, `appears`, which may be the
  # error that GitHub answers a lookup of the branch with.
  Held = Data.define(:tips, :verdicts, :commits, :lacking, :differing, :apps, :error, :tags, :releases, :trunk,
                     :jobs, :branches, :refuses, :appears)
  EMPTY = { tips: {}, verdicts: {}, commits: {}, lacking: true, differing: false, apps: [], error: nil, tags: {},
            releases: [], trunk: [], jobs: [], branches: {}, refuses: nil, appears: nil }.freeze

  attr_reader :requests

  def self.commit(sha, message) = Cutter::BuildCop::Commit.new(sha:, message:, parents: [])

  def initialize(settings: nil, published: {}, **state)
    @held = Held.new(**EMPTY, **state)
    @settings = settings
    # When GitHub published the release of each tag that has one, by its
    # name.
    @published = published
    @requests = []
  end

  def file(_path, _commit) = @settings

  def problem = nil

  def line_tips(prefix)
    @held.error&.then { raise it }
    @held.tips.select { |branch, _| branch.start_with?("#{prefix}release/") }
  end

  def tested(_workflow, branch, commit) = @held.verdicts.values_at(commit, branch).compact.first || :passed

  def lacks?(_tip, _commit) = @held.lacking

  def commits(_base, head)
    @held.error&.then { raise it }
    @held.commits.fetch(head, [])
  end

  def workflows_differ?(_commit) = @held.differing

  def published_at(tag) = @published[tag]

  def app? = @held.apps.any?

  def app_problem = nil

  def app_credentials = @held.apps.first

  def start_workflow(workflow, branch)
    @held.error&.then { raise it }
    @requests << Started.new(workflow, branch)
  end
end
