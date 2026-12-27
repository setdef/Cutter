# frozen_string_literal: true

require_relative "prose"
require_relative "refusal"

module Cutter
  module CommandLine
    class ConnectedJob
      def self.differing(jobs, workflow)
        Refusal.new("#{jobs.size} jobs that differ in their workflow or their environment call Cutter's #{workflow}, " \
                    "in #{Prose.list(jobs.map(&:place).uniq)}; keep one of them, and run this again")
      end

      def initialize(file, environment)
        @file = file
        @environment = environment
      end

      # @dynamic environment
      attr_reader :environment

      def workflow = File.basename(@file)

      def place = @file

      def to_a = [@file, @environment]
    end
  end
end
