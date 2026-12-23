# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "hold"

module Cutter
  class VersionStart
    def initialize(github, said)
      @github = github
      @said = said
    end

    def on_pushed(commit)
      short = commit[0, 7].to_s
      wrote = @said.wrote(short)
      guarding(wrote, short) { start(wrote) }
    end

    def on_untested(tip)
      # GitHub may create the run it was asked for on a branch at the commit
      # before one just pushed there, so the commit that states the version
      # may have no run.
      short = tip[0, 7].to_s
      found = @said.untested(short)
      guarding(found, short) { start(found) unless tested?(tip) }
    end

    private

    def tested?(tip) = @github.runs_of(@said.workflow, tip).any?(&:of_commit?)

    def start(said)
      workflow = @said.workflow
      @github.start_workflow(workflow, @said.branch)
      Hold.notice("#{said}, and started #{workflow} there")
    end

    def guarding(said, commit)
      yield
    rescue GitHub::Error
      Hold.warning("#{said}, and #{@said.workflow} did not start there: #{$ERROR_INFO}; the next run on " \
                   "#{@said.branch} tests #{commit}")
    end
  end
end
