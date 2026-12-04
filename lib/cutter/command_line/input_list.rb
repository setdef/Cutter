# frozen_string_literal: true

module Cutter
  module CommandLine
    class InputList
      def self.deleted(moves, outcome)
        new("Delete these inputs from your workflows, which #{outcome.name} #{outcome.holds}:", moves.deleted)
      end

      def self.kept(moves, outcome)
        new("Keep these inputs. Cutter reads the release settings, and the build cop's, each all from " \
            "#{outcome.name} or all from the inputs, so one that can't move keeps the others with it:", moves.kept)
      end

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
