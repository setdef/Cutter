# frozen_string_literal: true

module Cutter
  module BuildCop
    class Listing
      def initialize(jobs)
        @listed = [*jobs.red, *jobs.passed].map(&:to_s)
        @skipped = jobs.skipped.map { SkippedName.new(it) }
      end

      def lacking(list)
        # GitHub lists a skipped matrix, or a skipped call of a workflow, as one
        # job, so a job may be missing though its workflow has it.
        hidden = list.names.select { |name| @skipped.any? { it.covers?(name) } }
        list.beyond(@listed + hidden)
      end

      class SkippedName
        def initialize(name)
          # GitHub never fills in an expression in the name of a job it skipped.
          @stem, @expression, = name.partition("${{")
        end

        def covers?(name)
          return name.start_with?(@stem) unless @expression.empty?

          name == @stem || name.start_with?("#{@stem} (", "#{@stem} / ")
        end
      end
      private_constant :SkippedName
    end
  end
end
