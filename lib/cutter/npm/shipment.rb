# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "../unpublishable"
require_relative "problem"
require_relative "unshown"

module Cutter
  module Npm
    class Shipment
      def initialize(waves, version)
        @waves = waves
        @version = version
        @problems = []
        # The packages npm doesn't have, which another may need.
        @missing = []
      end

      # @dynamic problems
      attr_reader :problems

      def depth = @waves.size

      def publish(wave, delivery)
        sent = @waves.fetch(wave, []).select { delivered?(it, delivery) }
        sent.select { awaited(wave).include?(it.name) }
      end

      def unshown(late)
        (@waves.flatten(1) & late).each do |package|
          @missing << package.name
          @problems << Unshown.new(package)
        end
      end

      private

      def awaited(wave)
        # A package that is held back already needs no wait.
        @waves.drop(wave + 1).flatten.reject { it.held(@missing) }.flat_map(&:needs)
      end

      def delivered?(package, delivery)
        text = package.held(@missing) || refused(package, delivery)
        return true unless text

        @missing << package.name
        @problems << Problem.new(text)
        false
      end

      def refused(package, delivery)
        delivery.publish(package, @version)
      rescue GitHub::Error, Unpublishable
        # One package that npm can't be asked about holds back only what
        # needs it.
        $ERROR_INFO.to_s
      end
    end
  end
end
