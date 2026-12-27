# frozen_string_literal: true

require_relative "batch"
require_relative "convoy"
require_relative "problem"
require_relative "shipment"
require_relative "stock"
require_relative "stopped_shipment"

module Cutter
  module Npm
    class Publishing
      def initialize(registry, trust, delivery, repository)
        @registry = registry
        @trust = trust
        @delivery = delivery
        @repository = repository
      end

      def load(packages, version)
        faults = packages.filter_map { it.fault(version.to_s, @repository) }
        faults.empty? ? stocked(Batch.new(packages), version) : StoppedShipment.of(faults)
      end

      def ship(shipments) = Convoy.new(shipments, @delivery).send_off

      private

      def stocked(batch, version)
        stock = Stock.new(batch.ordered, @registry)
        stops = stock.conflicts + batch.lacking(@registry)
        return StoppedShipment.of(stops) unless stops.empty?

        @delivery.pass(stock.there)
        shipped(batch, stock.waiting, version)
      end

      def shipped(batch, waiting, version)
        # npm says no to one package before Cutter has published another, so
        # that no release stops halfway for want of a setup.
        untrusted = @trust.problems(waiting)
        untrusted.empty? ? Shipment.new(batch.waves_of(waiting), version) : StoppedShipment.new(untrusted)
      end
    end
  end
end
