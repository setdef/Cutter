# frozen_string_literal: true

require_relative "issues/desk"

module Cutter
  module Issues
    class Unfiled
      def settle(_concerns, _cleared, status) = status
    end

    # What a run that files no issue tells nobody with.
    NOBODY = Unfiled.new

    def self.desk(env, tracker, step)
      env.fetch("CUTTER_ISSUES") == "true" ? Desk.new(tracker, run(env), step) : NOBODY
    end

    def self.run(env)
      id = env.fetch("GITHUB_RUN_ID")
      "[Run #{id}](#{env.fetch('GITHUB_SERVER_URL')}/#{env.fetch('GITHUB_REPOSITORY')}/actions/runs/#{id})"
    end
  end
end
