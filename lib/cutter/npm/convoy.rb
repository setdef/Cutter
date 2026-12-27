# frozen_string_literal: true

module Cutter
  module Npm
    class Convoy
      def initialize(shipments, delivery)
        @shipments = shipments
        @delivery = delivery
      end

      def send_off
        # The releases of a run don't need each other, so their waves go out
        # together, and one wait serves them all.
        @shipments.map(&:depth).max.to_i.times { wave(it) }
      end

      private

      def wave(number)
        late = @delivery.await(@shipments.flat_map { it.publish(number, @delivery) })
        @shipments.each { it.unshown(late) }
      end
    end
  end
end
