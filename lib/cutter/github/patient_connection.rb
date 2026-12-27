# frozen_string_literal: true

module Cutter
  module GitHub
    class PatientConnection
      def initialize(connection, waits, log)
        @connection = connection
        @waits = waits
        @log = log
      end

      def request(...) = patiently { @connection.request(...) }

      def follow(link) = patiently { @connection.follow(link) }

      def upload(...) = patiently { @connection.upload(...) }

      private

      def patiently
        # A request that GitHub refused for a limit did nothing, so it can be
        # made again.
        response = yield
        response = yield while @waits.over?(response.limit, @log)
        response
      end
    end
  end
end
