# frozen_string_literal: true

require_relative "report"

module Cutter
  module BuildCop
    class Unsettled < Report
      def initialize(failure, passed, commit:)
        super(failure, "#{passed}. GitHub canceled each rerun since that would show whether the failure is " \
                       "#{commit.short}'s, so the build cop reverts nothing.", commit:)
      end
    end
  end
end
