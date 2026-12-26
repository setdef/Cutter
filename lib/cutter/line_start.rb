# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "line_outcome"
require_relative "started_line"

module Cutter
  class LineStart
    def initialize(line, carrier)
      @line = line
      @carrier = carrier
    end

    def after_push(done)
      # GitHub starts no workflow for a push made with the run's token.
      StartedLine.new(ci(done, LineOutcome), per_push.start(@line.branch))
    end

    def on_untested(found)
      StartedLine.new(ci(found, LineUnsettled), per_push.start_untested(@line.branch, @line.tip))
    end

    private

    def per_push = @carrier.per_push

    def ci(done, kind)
      workflow = @carrier.workflow
      @carrier.github.start_workflow(workflow, @line.branch)
      kind.new(@line, "#{done}, and started #{workflow} there.")
    rescue GitHub::Error
      LineWarning.new(@line, "#{done}. #{$ERROR_INFO}; the next run of #{workflow} on #{@line} tests it.")
    end
  end
end
