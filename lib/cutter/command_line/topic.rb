# frozen_string_literal: true

require_relative "flags"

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

      def page(manual) = manual.page(@about, @usage, Flags.summary([*Flags::GLOBAL, *@options]))

      def name = @usage.split.first
    end
  end
end
