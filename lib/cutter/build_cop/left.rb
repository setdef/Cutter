# frozen_string_literal: true

require_relative "concerns"

module Cutter
  module BuildCop
    class Left
      def initialize(taken)
        @lines = taken.group_by(&:branch).transform_values { it.flat_map(&:left) }
      end

      def settle(desk, status)
        desk.settle(red.map { |branch, lines| Concerns.branch(branch, lines) }, cleared, status)
      end

      private

      def red = @lines.reject { |_branch, lines| lines.empty? }

      def cleared
        # A run that took its steps got past the requests every run makes.
        [Concerns::SETUP, *(@lines.keys - red.keys).map { Concerns.key(it) }]
      end
    end
  end
end
