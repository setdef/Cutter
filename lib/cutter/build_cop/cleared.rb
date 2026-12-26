# frozen_string_literal: true

module Cutter
  module BuildCop
    class Cleared
      def initialize(shown, wanted)
        @shown = shown
        @wanted = wanted
      end

      def lacking
        # Only a job that wasn't in the branch's runs before is one that a commit
        # added. Any other may run on the branch alone.
        @shown.lacking(@wanted.added)
      end

      def left = @wanted.failed.beyond([*@shown.passes.names, *lacking.names])
    end
  end
end
