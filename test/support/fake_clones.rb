# frozen_string_literal: true

require "cutter/build_cop/unpushed"

class FakeClones
  # What git and GitHub say of a push that GitHub refuses the run's token for
  # a workflow file.
  WORKFLOWS = "GitHub refused the push to trunk: [remote rejected] (refusing to allow a GitHub App to create or " \
              "update workflow)"
  # What a test sets each clone to answer: the conflicts of a revert, the
  # problem of a push, or nil, what GitHub
  # says to each push with the run's token that it refuses, before it takes
  # the others, and the SHAs of the commits that only name
  # the commit their line names, and undo none of it.
  Answers = Data.define(:conflicts, :problem, :refusals, :mentions)

  class Clone
    # A clone reverts and pushes as its answers say, and records each revert
    # and push, a push with other credentials as `:app_push`. A commit
    # undoes the commit it names, but for those whose SHAs the answers list
    # as mentions.
    attr_reader :branch, :events, :asked

    def initialize(branch, answers)
      @branch = branch
      @answers = answers
      @events = []
      @asked = []
    end

    def revert(commit, message)
      @events << [commit, message]
      @answers.conflicts
    end

    def undoes?(later, commit)
      @asked << [later, commit]
      !@answers.mentions.include?(later)
    end

    def push
      landed = pushed(:push)
      refusal = @answers.refusals.shift
      refusal ? Cutter::BuildCop::Unpushed.new(refusal) : landed
    end

    def push_with(_credentials) = pushed(:app_push)

    private

    def pushed(event)
      @events << event
      @answers.problem
    end
  end

  attr_reader :made

  def initialize(conflicts: [], problem: nil, refusals: [], mentions: [])
    @answers = Answers.new(conflicts:, problem:, refusals:, mentions:)
    @made = []
  end

  def of(branch) = Clone.new(branch, @answers).tap { @made << it }

  def events = @made.flat_map(&:events)

  def asked = @made.flat_map(&:asked)
end
