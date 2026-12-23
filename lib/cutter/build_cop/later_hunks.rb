# frozen_string_literal: true

module Cutter
  module BuildCop
    class LaterHunks
      def initialize(hunks)
        @hunks = hunks
      end

      def spare?(change) = @hunks.all? { it.clear_of?(change.reach) }

      def place(change)
        added = change.added
        added.moved(@hunks.select { it.above?(added) }.sum(&:growth))
      end
    end
  end
end
