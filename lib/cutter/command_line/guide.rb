# frozen_string_literal: true

module Cutter
  module CommandLine
    class Guide
      def initialize(summary, about)
        @summary = summary
        @about = about
      end

      # @dynamic summary, about
      attr_reader :summary, :about
    end
  end
end
