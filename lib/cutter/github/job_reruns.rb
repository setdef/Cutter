# frozen_string_literal: true

require_relative "error"

module Cutter
  module GitHub
    class JobReruns
      def initialize(connection, repository)
        @connection = connection
        @path = "#{repository}/actions"
      end

      def failed(run) = request("runs/#{run}/rerun-failed-jobs")

      def one(job) = request("jobs/#{job}/rerun")

      private

      def request(what)
        # A token that may not rerun is refused the same way in every run. Any
        # other 4xx can be a run that changed since the build cop read it.
        @connection.request("POST", "#{@path}/#{what}").rejecting(Denied).check
      end
    end
  end
end
