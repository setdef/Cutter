# frozen_string_literal: true

require_relative "option_table"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Topic
      def initialize(usage, summary, about, options = [])
        @usage = usage
        @summary = summary
        @about = about
        @options = options
      end

      # @dynamic usage, summary, about, options
      attr_reader :usage, :summary, :about, :options

      def taking(options)
        foreign = options.beyond([*OptionTable::GLOBAL, *@options])
        foreign.empty? ? options : raise(UsageError.foreign(name, OptionTable.word(foreign.fetch(0))))
      end

      def page(manual) = manual.page(@about, @usage, OptionTable.summary([*OptionTable::GLOBAL, *@options]))

      def name = @usage.split.first
    end
  end
end
