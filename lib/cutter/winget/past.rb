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

      def raised(version, assets)
        revision = Revision.new(@version.to_s, version, assets)
        @texts.transform_values { revision.of(it) }
      end
    end
  end
end
