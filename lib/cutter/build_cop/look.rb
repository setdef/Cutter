# frozen_string_literal: true

require_relative "rerun"

module Cutter
  module BuildCop
    class Look < Rerun
      def summary
        said("The commit after it fails the same, so the failure isn't that commit's. The build cop runs the failed " \
             "jobs here again, to see whether the failure has ended: #{failure.red_jobs}.")
      end
    end
  end
end
