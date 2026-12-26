# frozen_string_literal: true

require_relative "report"
require_relative "reruns"

module Cutter
  module BuildCop
    class Incomparable < Report
      def initialize(failure, passed, commit:)
        super(failure, "#{passed} only at another time. The build cop runs the two again only until the job has had " \
                       "#{Reruns::ATTEMPTS} attempts, and it never ran at both at once, so the build cop can't tell " \
                       "whether the failure is #{commit.short}'s, and reverts nothing.", commit:)
      end
    end
  end
end
