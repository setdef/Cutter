# frozen_string_literal: true

module Cutter
  class PushAnswer
    # What #problem returns when another push came first.
    RACED = :raced
    # git's line, with --porcelain, for a branch it didn't push because the
    # branch has commits the push lacks: ones it knows, or ones it has never
    # fetched.
    LOST = /^!\t[^\t]*\t\[rejected\] \((?:non-fast-forward|fetch first)\)$/

    def initialize(out, pushed)
      @out = out
      @pushed = pushed
    end

    def problem
      return if @pushed

      LOST.match?(@out) ? RACED : "GitHub refused the push to trunk: #{refusal}"
    end

    private

    def refusal
      line = @out.lines.find { it.start_with?("!") }
      line ? line.split("\t").last.to_s.strip : "no answer"
    end
  end
end
