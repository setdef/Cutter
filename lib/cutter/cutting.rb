# frozen_string_literal: true

require_relative "line_outcome"
require_relative "line_start"

module Cutter
  class Cutting
    def initialize(line, carrier)
      @line = line
      @carrier = carrier
    end

    def outcome
      return exists if github.branch(@line.branch).commit
      return run_token unless github.workflows_differ?(@line.tip)

      github.app? ? app_token : without_app
    end

    private

    def github = @carrier.github

    def done = "Cut #{@line} from #{@line.short}"

    def exists = LineOutcome.new(@line, "#{@line} exists already, so Cutter cut no branch.")

    def run_token
      github.branch(@line.branch).point(@line.tip)
      # GitHub starts no workflow for a branch made with the run's token.
      LineStart.new(@line, @carrier).outcome(done)
    end

    def app_token
      github.branch_with_app(@line.branch).point(@line.tip)
      LineOutcome.new(@line, "#{done}.")
    end

    def without_app
      LineNotice.new(@line, "The workflow files at #{@line.short} differ from the default branch's, and GitHub " \
                            "refuses the run's token a branch there, so Cutter cut no #{@line}: give the release " \
                            "workflow a GitHub App, or cut it yourself.")
    end
  end
end
