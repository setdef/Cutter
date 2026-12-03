# frozen_string_literal: true

require_relative "error"

module Cutter
  module GitHub
    class FailedJobsRerun
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def request(run)
        # A token that may not rerun is refused the same way in every run. Any
        # other 4xx can be a run that changed since the build cop read it.
        @connection.request("POST", "#{@repository}/actions/runs/#{run}/rerun-failed-jobs").rejecting(Denied).check
      end
    end
  end
end
