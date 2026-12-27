# frozen_string_literal: true

module Cutter
  module Npm
    class Batch
      def self.sorted(packages)
        names = packages.map(&:name)
        ready, rest = packages.partition { !it.needs.intersect?(names) }
        # Two packages that need each other have no better order.
        ready.empty? ? rest : ready + sorted(rest)
      end

      def initialize(packages)
        @packages = packages
      end

      def ordered
        # Nobody may install a package whose platform's isn't on npm yet.
        @ordered ||= Batch.sorted(@packages)
      end

      def needed?(package) = @packages.any? { it.needs.include?(package.name) }

      def mains = @packages.reject { needed?(it) }

      def lacking(registry)
        built = @packages.map(&:name)
        ordered.flat_map { it.lacking(it.needs - built, registry) }
      end
    end
  end
end
