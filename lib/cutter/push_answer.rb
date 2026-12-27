# frozen_string_literal: true

require_relative "denied_status"
require_relative "record_again"

module Cutter
  class PushAnswer
    # What #problem returns when another push came first.
    RACED = :raced
    # git's line, with --porcelain, for a branch it didn't push because the
    # branch has commits the push lacks: ones it knows, or ones it has never
    # fetched.
    LOST = /^!\t[^\t]*\t\[rejected\] \((?:non-fast-forward|fetch first)\)$/

    # What #problem returns when git failed to push, and GitHub gave no
    # refusal.
    FAILED = RecordAgain.to("git push failed")

    def initialize(out, pushed, branch, err = "")
      @out = out
      @pushed = pushed
      @branch = branch
      @err = err
    end

    def unpushed_or_denied(raced, failed) = denied || unpushed(raced, failed)

    def denied
      code = DeniedStatus.new(@err).code
      "GitHub answered #{code} to the push to #{@branch}" if code && !@pushed
    end

    def raced? = !@pushed && LOST.match?(@out)

    def problem = unpushed(RACED, FAILED)

    def refused? = unpushed(nil, nil) ? true : false

    def unpushed(raced, failed)
      return if @pushed
      return raced if raced?

      refusal&.then { "GitHub refused the push to #{@branch}: #{it}" } || failed
    end

    private

    def refusal
      line = @out.lines.find { it.start_with?("!") }
      line.split("\t").last.to_s.strip if line
    end
  end
end
