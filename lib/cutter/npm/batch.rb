# frozen_string_literal: true

require_relative "standing"

module Cutter
  module Npm
    class Batch
      def self.waves(packages)
        names = packages.map(&:name)
        ready, rest = packages.partition { !it.needs.intersect?(names) }
        # Two packages that need each other have no better order.
        return [rest].reject(&:empty?) if ready.empty?

        [ready, *waves(rest)]
      end

      def initialize(packages)
        @packages = packages
      end

      def waves
        # Nobody may install a package whose platform's isn't on npm yet.
        @waves ||= Batch.waves(@packages)
      end

      def ordered = waves.flatten(1)

      def waves_of(chosen) = waves.map { it & chosen }.reject(&:empty?)

      def lacking(registry)
        built = @packages.map(&:name)
        ordered.flat_map { Standing.new(it, registry).lacking(built) }
      end
    end
  end
end
