# frozen_string_literal: true

require_relative "blame"
require_relative "culprit"
require_relative "report"

module Cutter
  module BuildCop
    class Found
      # @dynamic commit
      attr_reader :commit

      def initialize(failure, suspects, commit)
        @failure = failure
        @suspects = suspects
        @commit = commit
      end

      def parent = @commit.parent

      def only(jobs) = Found.new(@failure.only(jobs), @suspects, @commit)

      def blamed = Culprit.new(@failure, Blame.new(@commit, finding)).decision

      def parent_fails
        Report.new(@failure, "#{sentence}, and its parent, #{parent[0, 7]}, fails them too, so the break came from " \
                             "before it, or from outside the code, and the build cop reverts nothing.", commit: @commit)
      end

      def bisecting = "bisecting the #{@suspects.size} commits it tested #{@failure.red_jobs.since} found"

      private

      # @dynamic failure
      attr_reader :failure

      def sentence = "B#{finding.delete_prefix('b')}"

      def finding = "#{bisecting} that #{@commit.short} is the first that #{@failure.red_jobs.first_to}"
    end
  end
end
