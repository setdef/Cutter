# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "line_outcome"

module Cutter
  class LineStart
    def initialize(line, carrier)
      @line = line
      @carrier = carrier
    end

    def outcome(done, kind = LineOutcome)
      workflow = @carrier.workflow
      # GitHub starts no workflow for a push made with the run's token.
      @carrier.github.start_workflow(workflow, @line.branch)
      kind.new(@line, "#{done}, and started #{workflow} there.")
    rescue GitHub::Error
      LineWarning.new(@line, "#{done}. #{$ERROR_INFO}; the next run of #{workflow} on #{@line} tests it.")
    end
  end
end
