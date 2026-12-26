# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "github/error"
require_relative "per_push_start"

module Cutter
  class PerPushWorkflow
    def self.of(env, github)
      file = env.settings.per_push_workflow
      # Cutter starts the CI workflow already, and a commit gets one run of it.
      new(file == CallerWorkflow.file(env) ? "" : file, github)
    end

    def initialize(file, github)
      @file = file
      @github = github
    end

    def start(branch) = trying(branch) { started(branch) }

    def start_untested(branch, tip)
      # A push by a person, or with the App's token, starts the workflow, so
      # the tip may have a run of it though it has none of the CI workflow.
      trying(branch) { @github.runs_of(@file, tip).any?(&:of_commit?) ? [] : started(branch) }
    end

    private

    def trying(branch)
      @file.empty? ? [] : yield
    rescue GitHub::Error
      [FailedPerPushStart.new(@file, branch, GitHub::Error.caught)]
    end

    def started(branch)
      @github.start_workflow(@file, branch)
      [PerPushStart.new(@file, branch)]
    end
  end
end
