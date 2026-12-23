# frozen_string_literal: true

require_relative "failure"

module Cutter
  module Issues
    class WarnedFailure < Failure
      UNTOLD = "Cutter can't file an issue for what this run left undone, which only the run's page says"

      def untold
        say(:warning, UNTOLD)
        0
      end
    end
  end
end
