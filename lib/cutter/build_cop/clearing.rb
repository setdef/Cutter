# frozen_string_literal: true

module Cutter
  module BuildCop
    class Clearing
      def initialize(jobs, before)
        @lacking = jobs.among(before.lacking)
        @passed = jobs.beyond(@lacking.names)
        @run = before.run
      end

      def to_s
        shown = [("passes #{@passed}" if @passed.any?), ("has no #{@lacking}" if @lacking.any?)].compact
        "#{shown.join(' and ')} in #{@run}"
      end
    end
  end
end
