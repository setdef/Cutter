# frozen_string_literal: true

require_relative "bisect"

module Cutter
  module BuildCop
    class Untried
      def initialize(trial)
        @trial = trial
      end

      def failing = nil

      def short = @trial.short

      def pending(failure, suspects) = Bisect.next(failure, suspects, @trial)
    end
  end
end
