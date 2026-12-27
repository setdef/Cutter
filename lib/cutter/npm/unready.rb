# frozen_string_literal: true

require_relative "problem"
require_relative "stopped_shipment"

module Cutter
  module Npm
    class Unready
      NODELESS = "Node.js, which npm runs on, could not be downloaded"

      def initialize(text)
        @text = text
      end

      def load(_packages, _version) = StoppedShipment.new(Problem.all([@text]))

      def ship(_shipments) = nil
    end
  end
end
