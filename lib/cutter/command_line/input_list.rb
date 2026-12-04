# frozen_string_literal: true

module Cutter
  module CommandLine
    class InputList
      def initialize(heading, inputs)
        @heading = heading
        @inputs = inputs
      end

      def text = @inputs.empty? ? "" : "\n#{@heading}\n#{lines}"

      private

      def lines
        # A line for each job, in the order the workflows give them.
        @inputs.group_by { [it.file, it.job] }.map do |(file, job), inputs|
          "  #{file}, job #{job}: #{inputs.map(&:named).join(', ')}\n"
        end.join
      end
    end
  end
end
