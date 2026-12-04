# frozen_string_literal: true

require_relative "option_table"

module Cutter
  module CommandLine
    class Takes
      def initialize(options = [])
        @options = options
      end

      def keys = [*OptionTable::GLOBAL, *@options]

      def summary = OptionTable.summary(keys)
    end
  end
end
