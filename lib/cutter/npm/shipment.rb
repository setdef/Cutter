# frozen_string_literal: true

require_relative "problem"

module Cutter
  module Npm
    class Shipment
      def initialize(batch, version, delivery)
        @batch = batch
        @version = version
        @delivery = delivery
        # The packages npm doesn't have, which another may need.
        @missing = []
      end

      def problems(waiting) = Problem.all(@batch.ordered.intersection(waiting).filter_map { unsent(it) })

      private

      def unsent(package)
        text = package.held(@missing) || refused(package)
        @missing << package.name if text
        text
      end

      def refused(package)
        @delivery.publish(package, @version) || (@delivery.await(package) if @batch.needed?(package))
      end
    end
  end
end
