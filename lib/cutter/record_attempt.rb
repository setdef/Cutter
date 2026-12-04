# frozen_string_literal: true

require "English"
require_relative "fetch_answer"
require_relative "git"
require_relative "push_answer"
require_relative "record_again"

module Cutter
  class RecordAttempt
    # What #result returns when the push landed.
    PUSHED = :pushed
    WORKFLOWS = %r{\A\.github/workflows(?:/|\z)}

    def initialize(checkout:, changelog:, command:, record:)
      @checkout = checkout
      @changelog = changelog
      @command = command
      @record = record
    end

    def result
      # Each try starts from the branch as it stands then, so a try after a
      # lost race writes the changelog and runs the command again on the new
      # tip.
      fetch
      @changelog.write || @command.problem(@checkout.folder) || commit_and_push
    end

    def doubt = @changelog.doubt

    private

    def fetch
      FetchAnswer.guarding(@checkout.branch) { @checkout.fetch }
    rescue FetchDenied
      # GitHub refuses the fetch in every run, so no later run records it.
      raise
    rescue GitFailure
      raise Unfetched, RecordAgain.to($ERROR_INFO.to_s)
    end

    def commit_and_push
      workflow = @checkout.stage.find { WORKFLOWS.match?(it) }
      return "the record-command changed #{workflow}, which the run's token can't push" if workflow

      @checkout.commit("chore: record #{@record.tag} in the changelog")
      @checkout.push.problem || PUSHED
    end
  end
end
