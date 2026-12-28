# frozen_string_literal: true

module Cutter
  module CommandLine
    class PushTrigger
      def initialize(given)
        # A workflow may have the trigger with nothing below it.
        @given = Hash.try_convert(given).to_h
      end

      def for?(branch)
        return named?("branches", branch) if @given.key?("branches")

        # A trigger with tags alone runs for no branch.
        !@given.key?("tags") && !named?("branches-ignore", branch)
      end

      private

      def named?(key, branch) = [*@given[key]].any? { File.fnmatch(it.to_s, branch) }
    end
  end
end
