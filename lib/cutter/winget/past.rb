# frozen_string_literal: true

require_relative "revision"

module Cutter
  module WinGet
    class Past
      # @dynamic version
      attr_reader :version

      def initialize(version, texts)
        @version = version
        @texts = texts
      end

      def whole
        # A branch that somebody deleted has none of its files.
        self if @texts.any? && @texts.values.none?(&:empty?)
      end

      def raised(version, assets)
        revision = Revision.new(@version.to_s, version, assets)
        @texts.transform_values { revision.of(it) }
      end
    end
  end
end
