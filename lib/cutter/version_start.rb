# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "hold"
require_relative "holds"

module Cutter
  class VersionStart
    def initialize(github, said)
      @github = github
      @said = said
      @per_push = said.per_push(github)
    end

    def on_pushed(commit)
      short = commit[0, 7].to_s
      wrote = @said.wrote(short)
      Holds.new([guarding(wrote, short) { start(wrote) }, *@per_push.start(@said.branch)])
    end

    def on_untested(tip)
      # GitHub may create the run it was asked for on a branch at the commit
      # before one just pushed there, so the commit that states the version
      # may have no run.
      short = tip[0, 7].to_s
      found = @said.untested(short)
      hold = guarding(found, short) { start(found) unless tested?(tip) }
      Holds.new([hold, *@per_push.start_untested(@said.branch, tip)]) if hold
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
