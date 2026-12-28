# frozen_string_literal: true

require_relative "../series"
require_relative "clear"
require_relative "verbatim"

module Cutter
  module BuildCop
    class StandingVersion < Clear
      def self.named(commit) = "Cutter's commit #{commit.short} for #{Series.new(commit.released_tags.to_a)}"

      # @dynamic commit, run
      attr_reader :commit, :run

      def initialize(branch, commit, run, why)
        super(branch, "#{Verbatim.new(branch)} waits for a person. #{why}")
        @commit = commit.sha
        @run = run
      end

      def action = "report"

      def stops? = true
    end
  end
end
