# frozen_string_literal: true

require_relative "concerns"

module Cutter
  module BuildCop
    class Left
      def initialize(taken)
        @taken = taken.group_by(&:branch)
        @lines = @taken.transform_values { it.flat_map(&:left) }
      end

      def settle(desk, status)
        desk.settle(red.map { |branch, lines| Concerns.branch(branch, lines) }, cleared, status)
      end

      private

      def red = @lines.reject { |_branch, lines| lines.empty? }

      def cleared
        # A run that took its steps got past the requests every run makes.
        [Concerns::SETUP, *(@taken.keys - red.keys - pending).map { Concerns.key(it) }]
      end

      def pending
        # The branch may turn red for the same cause again, and a person who
        # heard of it once would hear of it again in another issue.
        @taken.select { |_branch, taken| taken.any?(&:pending?) }.keys
      end
    end
  end
end
