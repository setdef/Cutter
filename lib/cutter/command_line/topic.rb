# frozen_string_literal: true

require_relative "option_table"
require_relative "takes"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Topic
      def initialize(usage, summary, about, takes = Takes.new)
        @usage = usage
        @summary = summary
        @about = about
        @takes = takes
      end

      # @dynamic usage, summary, about
      attr_reader :usage, :summary, :about

      def taking(options)
        foreign = options.beyond(@takes.keys)
        foreign.empty? ? options : raise(UsageError.foreign(name, OptionTable.word(foreign.fetch(0))))
      end

      def page(manual) = manual.page(@about, @usage, @takes.summary)

      def name = @usage.split.first
    end
  end
end
