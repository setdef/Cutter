# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "line_fixes"
require_relative "line_outcome"
require_relative "line_wait"
require_relative "red_line"
require_relative "unread_line"

module Cutter
  class Carrier
    # What Cutter does with a line, by what the CI run on its tip says.
    CASES = { passed: LineFixes, running: LineWait, untested: UntestedLine, failed: RedLine }.freeze

    def initialize(github, clones, workflows, changelog)
      @github = github
      @clones = clones
      @workflows = workflows
      @changelog = changelog
    end

    # @dynamic github
    attr_reader :github

    def workflow = @workflows.batched

    def per_push = @workflows.per_push

    def clone_of(line) = @clones.of(line, @changelog)

    def refuses_run_token?(tip, clone)
      # GitHub refuses the run's token a ref at a commit whose workflow files
      # differ from the default branch's.
      github.workflows_differ?(tip) || clone.workflows_changed?(tip)
    end

    def onto(line, released, state)
      CASES.fetch(state).new(line, released, self).outcome
    rescue FetchDenied
      UnreadLine.new(line, $ERROR_INFO.to_s)
    rescue GitHub::Error, GitFailure
      # Each run decides again from the line as it stands, so a later one
      # carries what this one couldn't.
      LineWarning.new(line, "#{$ERROR_INFO}; a later run carries fixes onto #{line}.")
    end
  end
end
