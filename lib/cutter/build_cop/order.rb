# frozen_string_literal: true

require_relative "apart"
require_relative "overtaken"

module Cutter
  module BuildCop
    class Order
      def initialize(finding, before)
        @failing = finding.failing
        @failings = finding.failings
        @before = before
        @since = before.passes.since(@failings)
      end

      def broken
        # A failure from outside the repository may have begun after the commit
        # before passed, or ended before it started, so only a job that failed
        # on both sides of that pass is the commit's.
        @broken ||= @failing.named([*@since.failed_since(@failing).names, *added.names])
      end

      def apart = overtaken || early

      private

      def added
        # The commit before has no such job, so when it ran shows nothing more.
        @failings.twice(@failing.among(@before.lacking))
      end

      def overtaken = passed(@since)&.then { Overtaken.new(@before, it) }

      def early
        # GitHub runs no job again of a run that goes on.
        passed(@before.passes)&.then { Apart.new(@before, it) } unless @before.going?
      end

      def passed(passes) = passes.among(@failing).then { it if it.any? }
    end
  end
end
