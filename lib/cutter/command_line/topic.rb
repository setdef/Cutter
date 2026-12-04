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
        refuse_options(options)
        refuse_format(options.format)
        options
      end

      def page(manual) = manual.page(@about, @usage, @takes.summary)

      def name = @usage.split.first

      private

      def refuse_options(options)
        foreign = options.beyond(@takes.keys)
        raise UsageError.foreign(name, OptionTable.word(foreign.fetch(0))) unless foreign.empty?
      end

      def refuse_format(format)
        formats = @takes.formats
        raise UsageError.format(name, format, formats) unless formats.include?(format)
      end
    end
  end
end
