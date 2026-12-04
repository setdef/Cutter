# frozen_string_literal: true

require_relative "formats"
require_relative "option_table"

module Cutter
  module CommandLine
    class Takes
      def initialize(options = [], formats = Formats::ALL.keys, shared = OptionTable::GLOBAL)
        @options = options
        @formats = formats
        @shared = shared
      end

      # @dynamic formats
      attr_reader :formats

      def keys = [*@shared, *@options]

      def summary = OptionTable.summary(keys, @formats)
    end
  end
end
