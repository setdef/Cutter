# frozen_string_literal: true

module Cutter
  module CommandLine
    class Guide
      def initialize(summary, about, examples)
        @summary = summary
        @about = about
        @examples = examples
      end

      # @dynamic summary, about, examples
      attr_reader :summary, :about, :examples
    end
  end
end
