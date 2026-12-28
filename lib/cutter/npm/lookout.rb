# frozen_string_literal: true

require_relative "../github/error"
require_relative "../patience"
require_relative "../prose"
require_relative "refusal"
require_relative "standing"

module Cutter
  module Npm
    class Lookout
      # The seconds that Cutter waits for npm to show the packages it took,
      # and how many seconds apart it looks. npm has needed 25 minutes.
      LIMIT = 60 * 60
      PAUSE = 10
      LOOKS = LIMIT / PAUSE
      CLOCK = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

      def initialize(registry, log, patience: Patience.new(LOOKS, PAUSE), clock: CLOCK)
        @registry = registry
        @log = log
        @patience = patience
        @clock = clock
      end

      def await(packages)
        return [] if packages.empty?

        @log.puts "Cutter: waiting up to #{LIMIT / 60} minutes for npm to show #{Prose.list(packages.map(&:to_s))}"
        unshown(packages)
      end

      private

      def unshown(packages)
        # A look takes time too, so the number of looks alone bounds no wait.
        deadline = now + LIMIT
        left = packages
        @patience.seek { (left = still(left)).empty? || now >= deadline }
        left
      end

      def now = @clock.call

      def still(packages) = packages.reject { shown?(it) }

      def shown?(package)
        Standing.new(package, @registry.unlogged).there?
      rescue GitHub::Error, Refusal
        # A request that fails says nothing of the package, and a later look
        # may get an answer.
        false
      end
    end
  end
end
