# frozen_string_literal: true

require_relative "prose"
require_relative "refusal"

module Cutter
  module CommandLine
    class ConnectedJob
      def self.differing(jobs, sought)
        Refusal.new("#{jobs.size} jobs that differ in their workflow or their environment call Cutter's #{sought}, " \
                    "in #{Prose.list(jobs.map(&:place).uniq)}; keep one of them, and run this again")
      end

      def initialize(file, environment, excused)
        @file = file
        @environment = environment
        @excused = excused
      end

      # @dynamic environment
      attr_reader :environment

      def excused? = @excused

      def workflow = File.basename(@file)

      def place = @file

      def to_a = [@file, @environment]
    end
  end
end
