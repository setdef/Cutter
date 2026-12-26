# frozen_string_literal: true

module Cutter
  module BuildCop
    class Attempts
      def initialize(run, latest, github)
        @run = run
        @latest = latest
        @github = github
      end

      def newest
        attempt = @latest
        attempt = @github.attempt(@run, attempt.number - 1) until yield(attempt) || !attempt.again?
        attempt
      end
    end
  end
end
