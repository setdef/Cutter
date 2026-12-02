# frozen_string_literal: true

class FakeClones
  # What a test sets each clone to answer: the conflicts of a revert, the
  # problem of a push, or nil, and the SHAs of the commits that only name
  # the commit their line names, and undo none of it.
  Answers = Data.define(:conflicts, :problem, :mentions)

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

    def push = pushed(:push)

    def push_with(_credentials) = pushed(:app_push)

    private

    def pushed(event)
      @events << event
      @answers.problem
    end
  end

  attr_reader :made

  def initialize(conflicts: [], problem: nil, mentions: [])
    @answers = Answers.new(conflicts:, problem:, mentions:)
    @made = []
  end

  def of(branch) = Clone.new(branch, @answers).tap { @made << it }

  def events = @made.flat_map(&:events)

  def asked = @made.flat_map(&:asked)
end
