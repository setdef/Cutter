# frozen_string_literal: true

require_relative "allowance"
require_relative "download"
require_relative "exchange"
require_relative "patient_connection"
require_relative "waits"

module Cutter
  module GitHub
    class Wire
      def initialize(timeouts, log)
        @timeouts = timeouts
        @log = log
        # What GitHub allows the one token whose requests this sends.
        @allowance = Allowance.new
      end

      # @dynamic allowance
      attr_reader :allowance

      def response(request) = Exchange.new(request, @timeouts, @log).response.tap { @allowance.note(it.limit) }

      def bytes(request) = Download.new(request, @timeouts, @log).bytes

      def patient(connection, waits) = PatientConnection.new(connection, waits, @log)
    end
  end
end
