# frozen_string_literal: true

require_relative "stops"

module Cutter
  module BuildCop
    class SetupStops < Stops
      def initialize(desk, concerns, key)
        super
        @setup = concerns
      end

      def stopped(message, status) = file(@setup.stopped(message), status)
    end
  end
end
