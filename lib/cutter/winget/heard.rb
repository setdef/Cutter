# frozen_string_literal: true

module Cutter
  module WinGet
    class Heard
      def initialize(verdicts)
        @verdicts = verdicts
      end

      def tell(step, desk)
        @verdicts.flat_map(&:said).each { step.summarize("- WinGet: #{it}.") }
        desk.settle(@verdicts.flat_map(&:concerns), @verdicts.flat_map(&:cleared), 0)
      end
    end

    class Unheard
      LATER = "a later run of the build cop asks again what Microsoft says of the releases that Cutter proposed"

      def initialize(problem)
        @problem = problem
      end

      def tell(step, _desk)
        step.warning("#{@problem}; #{LATER}")
        0
      end
    end
  end
end
