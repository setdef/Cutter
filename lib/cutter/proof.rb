# frozen_string_literal: true

module Cutter
  class Proof
    def initialize(commit, allowance, run, tested = "its parent's")
      @commit = commit
      @allowance = allowance
      @run = run
      @tested = tested
    end

    def under(commit, allowance) = Proof.new(commit, allowance, @run, "#{@tested} parent's")

    def tell(step)
      step.output(outputs)
      step.notice(to_s)
    end

    def outputs = { proven: true, "run-id": @run.id, kind: @allowance.kind }

    def to_s = "#{@commit[0, 7]} proves nothing new: #{@allowance.said}, and every job of #{@tested} #{@run} passed."
  end

  class Doubt
    def initialize(commit, reason)
      @commit = commit
      @reason = reason
    end

    def under(_commit, _allowance) = nil

    def tell(step)
      step.output(outputs)
      step.notice(to_s)
    end

    def outputs = { proven: false, "run-id": "", kind: "" }

    def to_s = "#{@commit[0, 7]} may prove something new: #{@reason}."
  end

  class Expected < Doubt
    def tell(step)
      # A doubt that every run of its kind meets gets no annotation on the
      # run's page.
      step.output(outputs)
      step.summarize(to_s)
    end
  end

  class Unclaimed < Expected
    REASON = "it is no commit Cutter writes"

    def initialize(commit) = super(commit, REASON)
  end

  class OnTrial < Expected
    REASON = "the run is for a bisect/ branch, where the build cop tries a commit to see its jobs do their work"

    def initialize(commit) = super(commit, REASON)
  end
end
