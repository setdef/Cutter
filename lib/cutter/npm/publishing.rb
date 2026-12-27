# frozen_string_literal: true

require_relative "batch"
require_relative "problem"
require_relative "shipment"
require_relative "stock"

module Cutter
  module Npm
    class Publishing
      def initialize(registry, trust, delivery, repository)
        @registry = registry
        @trust = trust
        @delivery = delivery
        @repository = repository
      end

      def problems(packages, version)
        faults = packages.filter_map { it.fault(version.to_s, @repository) }
        faults.empty? ? stocked(Batch.new(packages), version) : Problem.all(faults)
      end

      private

      def stocked(batch, version)
        stock = Stock.new(batch.ordered, @registry)
        stops = stock.conflicts + batch.lacking(@registry)
        return Problem.all(stops) unless stops.empty?

        @delivery.pass(stock.there)
        shipped(Shipment.new(batch, version, @delivery), stock.waiting)
      end

      def shipped(shipment, waiting)
        return [] if waiting.empty?

        # npm says no to one package before Cutter has published another, so
        # that no release stops halfway for want of a setup.
        untrusted = @trust.problems(waiting)
        untrusted.empty? ? shipment.problems(waiting) : untrusted
      end
    end
  end
end
