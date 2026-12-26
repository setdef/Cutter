# frozen_string_literal: true

require_relative "branch_guard"
require_relative "branch_run"
require_relative "issues"
require_relative "logged_step"
require_relative "tag_run"
require_relative "trigger"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err, tracker)
      @env = env
      @err = err
      @step = LoggedStep.new(env, out)
      @desk = Issues.ci_desk(env, tracker, @step)
    end

    def run(github, checkouts)
      # Nothing is asked of GitHub until the run is one Cutter looks at.
      Trigger.new(@env).admit(passed: method(:pass), stopped: method(:stop)) { proceed(github, checkouts) }
    end

    private

    def proceed(github, checkouts)
      return guarded(github) { it.release(github, checkouts) } unless @env.fetch("GITHUB_REF_TYPE") == "tag"

      problem = github.problem
      problem ? stop(problem) : TagRun.new(@env, @step, @desk, @err).release(github, checkouts)
    end

    def guarded(github)
      BranchGuard.new(@env, @step, @desk).run(github) { yield BranchRun.new(@env, @step, @desk, @err) }
    end

    def pass(message)
      @step.pass(message)
      0
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
