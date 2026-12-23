# frozen_string_literal: true

require_relative "issues/desk"
require_relative "issues/warned_failure"

module Cutter
  module Issues
    class Unfiled
      def settle(_concerns, _cleared, status) = status
    end

    # What a run that files no issue tells nobody with.
    NOBODY = Unfiled.new

    def self.desk(env, tracker, step)
      files?(env) ? Desk.new(tracker, run(env), step) : NOBODY
    end

    def self.ci_desk(env, tracker, step)
      # The build cop reverts a commit for a red run of the caller's CI on a
      # branch, and no commit makes GitHub refuse an issue.
      return desk(env, tracker, step) unless files?(env) && env.fetch("GITHUB_REF_TYPE") == "branch"

      Desk.new(tracker, run(env), step, WarnedFailure)
    end

    def self.files?(env) = env.fetch("CUTTER_ISSUES") == "true"

    def self.run(env)
      id = env.fetch("GITHUB_RUN_ID")
      "[Run #{id}](#{env.fetch('GITHUB_SERVER_URL')}/#{env.fetch('GITHUB_REPOSITORY')}/actions/runs/#{id})"
    end
  end
end
