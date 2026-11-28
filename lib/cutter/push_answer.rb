# frozen_string_literal: true

require_relative "record_again"

module Cutter
  class PushAnswer
    # What #problem returns when another push came first.
    RACED = :raced
    # git's line, with --porcelain, for a branch it didn't push because the
    # branch has commits the push lacks: ones it knows, or ones it has never
    # fetched.
    LOST = /^!\t[^\t]*\t\[rejected\] \((?:non-fast-forward|fetch first)\)$/

    def initialize(out, pushed, branch)
      @out = out
      @pushed = pushed
      @branch = branch
    end

    def problem = unpushed(RACED, RecordAgain.to("git push failed"))

    def unpushed(raced, failed)
      return if @pushed
      return raced if LOST.match?(@out)

      refusal&.then { "GitHub refused the push to #{@branch}: #{it}" } || failed
    end

    private

    def refusal
      line = @out.lines.find { it.start_with?("!") }
      line.split("\t").last.to_s.strip if line
    end
  end
end
