# frozen_string_literal: true

class FakeClones
  class Clone
    # A clone reverts with the conflicts a test sets, answers a push with the
    # problem it sets, or nil, and records each revert and push.
    attr_reader :branch, :events

    def initialize(branch, conflicts, problem)
      @branch = branch
      @conflicts = conflicts
      @problem = problem
      @events = []
    end

    def revert(commit, message)
      @events << [commit, message]
      @conflicts
    end

    def push
      @events << :push
      @problem
    end
  end

  attr_reader :made

  def initialize(conflicts: [], problem: nil)
    @conflicts = conflicts
    @problem = problem
    @made = []
  end

  def of(branch) = Clone.new(branch, @conflicts, @problem).tap { @made << it }

  def events = @made.flat_map(&:events)
end
