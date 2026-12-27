# frozen_string_literal: true

module Cutter
  module PyPI
    class Shipment
      def initialize(program, token, step)
        @program = program
        @token = token
        @step = step
      end

      def problems(wheels)
        # A wheel over PyPI's limit of size, which only PyPI knows for a
        # project, is refused before any other wheel of the version is there.
        largest = wheels.max_by(1, &:size)
        smaller = wheels - largest
        refused = unsent(largest)
        refused.empty? ? unsent(smaller) : refused + held(smaller)
      end

      private

      def unsent(wheels) = wheels.filter_map { sent(it) }

      def sent(wheel)
        problem = @program.publish(wheel, @token)
        return problem if problem

        @step.summarize("Published #{wheel} to PyPI.")
        nil
      end

      def held(wheels)
        wheels.map { "Cutter held back #{it}, so that nobody finds the version for some platforms alone" }
      end
    end
  end
end
