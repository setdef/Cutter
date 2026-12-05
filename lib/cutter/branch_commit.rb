# frozen_string_literal: true

require "English"
require_relative "fetch_answer"
require_relative "git"
require_relative "push_answer"

module Cutter
  class BranchCommit
    # What #result returns when the push landed.
    PUSHED = :pushed
    WORKFLOWS = %r{\A\.github/workflows(?:/|\z)}

    def initialize(checkout:, change:, message:)
      @checkout = checkout
      @change = change
      @message = message
    end

    def result
      # Each try starts from the branch as it stands then, so a try after a
      # lost race changes the new tip.
      fetch
      @change.write || commit_and_push
    end

    private

    def fetch
      FetchAnswer.guarding(@checkout.branch) { @checkout.fetch }
    rescue FetchDenied
      # GitHub refuses the fetch in every run.
      raise
    rescue GitFailure
      raise Unfetched, $ERROR_INFO.to_s
    end

    def commit_and_push
      workflow = @checkout.stage.find { WORKFLOWS.match?(it) }
      return "#{@change.source} changed #{workflow}, which the run's token can't push" if workflow

      @checkout.commit(@message)
      @checkout.push.problem || PUSHED
    end
  end
end
