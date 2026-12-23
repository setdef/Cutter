# frozen_string_literal: true

module Cutter
  module BuildCop
    class RevertedText
      def initialize(changes, later)
        @changes = changes
        @later = later
      end

      def whole? = @changes.all? { @later.spare?(it) }

      def lines(parent, branch)
        # From the last change up, so that none moves the place of the next.
        @changes.reverse.reduce(branch) do |lines, change|
          @later.place(change).replaced(lines, change.removed.among(parent))
        end
      end
    end
  end
end
