# frozen_string_literal: true

module Cutter
  module CommandLine
    class Topic
      def initialize(usage, summary, about)
        @usage = usage
        @summary = summary
        @about = about
      end

      # @dynamic usage, summary, about
      attr_reader :usage, :summary, :about

      def name = @usage.split.first
    end
  end
end
