# frozen_string_literal: true

module Cutter
  module BuildCop
    class TryAgain
      def initialize(trial)
        @trial = trial
      end

      def to_s = @trial.branch.tried

      def take(_hands) = yield(@trial)
    end
  end
end
