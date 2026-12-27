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

  class Unclaimed < Doubt
    REASON = "it is no commit Cutter writes"

    def initialize(commit) = super(commit, REASON)

    def tell(step)
      # Nearly every commit is one, so it gets no annotation on the run's
      # page.
      step.output(outputs)
      step.summarize(to_s)
    end
  end
end
