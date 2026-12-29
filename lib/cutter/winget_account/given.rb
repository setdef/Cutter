# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "credential"

module Cutter
  module WinGetAccount
    class Given
      # @dynamic token, connection
      attr_reader :token, :connection

      def initialize(before, &connecting)
        # What reaches GitHub while there is no token of the account's.
        @before = before
        @connecting = connecting
        @token = ""
        @connection = before
      end

      def enter(token, setup)
        connection = @connecting.call(token)
        problem = Credential.new(connection, setup).problem
        raise CommandLine::Refusal, problem if problem

        @token = token
        @connection = connection
      end

      def forget
        @token = ""
        @connection = @before
      end
    end
  end
end
