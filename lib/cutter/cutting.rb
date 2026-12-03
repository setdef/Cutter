# frozen_string_literal: true

require "English"
require_relative "app_notice"
require_relative "failed_cut"
require_relative "github/error"
require_relative "line_outcome"
require_relative "line_start"

module Cutter
  class Cutting
    def initialize(line, carrier)
      @line = line
      @carrier = carrier
    end

    def outcome
      github.branch(@line.branch).commit ? exists : cut
    rescue GitHub::Error
      # A line is cut only in the run that publishes the version that begins
      # it, so no later run tries again.
      FailedCut.new(@line, $ERROR_INFO.to_s)
    end

    private

    def github = @carrier.github

    def cut
      return run_token unless github.workflows_differ?(@line.tip)

      github.app? ? app_token : without_app
    end

    def done = "Cut #{@line} from #{@line.short}"

    def exists
      # A look at a branch that a person cut says nothing of how it stands.
      LineUnsettled.new(@line, "#{@line} exists already, so Cutter cut no branch.")
    end

    def run_token
      github.branch(@line.branch).create(@line.tip)
      # GitHub starts no workflow for a branch made with the run's token.
      LineStart.new(@line, @carrier).outcome(done)
    end

    def app_token
      github.branch_with_app(@line.branch).create(@line.tip)
      LineOutcome.new(@line, "#{done}.")
    end

    def without_app
      AppNotice.new(@line, "The workflow files at #{@line.short} differ from the default branch's, and GitHub " \
                           "refuses the run's token a branch there, so Cutter cut no #{@line}: give the release " \
                           "workflow a GitHub App, or cut it yourself.", :cut)
    end
  end
end
