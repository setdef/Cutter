# frozen_string_literal: true

require_relative "apart"
require_relative "overtaken"

module Cutter
  module BuildCop
    class Order
      def initialize(finding, before)
        @failing = finding.failing
        @before = before
        @passes = before.passes
        @since = @passes.since(finding.failings)
      end

      def broken
        # A failure from outside the repository may have begun after the commit
        # before passed, or ended before it started, so only a job that failed
        # on both sides of that pass is the commit's.
        @broken ||= @since.failed_since(@failing)
      end

      def apart = overtaken || early

      private

      def overtaken = passed(@since)&.then { Overtaken.new(@before, it) }

      def early
        # GitHub runs no job again of a run that goes on.
        passed(@passes)&.then { Apart.new(@before, it) } unless @before.going?
      end

      def passed(passes) = passes.among(@failing).then { it if it.any? }
    end
  end
end
