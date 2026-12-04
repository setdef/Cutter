# frozen_string_literal: true

require_relative "formats"
require_relative "option_table"

module Cutter
  module CommandLine
    class Takes
      def initialize(options = [], formats = Formats::ALL.keys)
        @options = options
        @formats = formats
      end

      # @dynamic formats
      attr_reader :formats

      def keys = [*OptionTable::GLOBAL, *@options]

      def summary = OptionTable.summary(keys, @formats)
    end
  end
end
