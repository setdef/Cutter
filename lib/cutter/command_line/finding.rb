# frozen_string_literal: true

module Cutter
  module CommandLine
    class Finding
      def initialize(file, message)
        @file = file
        @message = message
      end

      # @dynamic file, message
      attr_reader :file, :message

      def to_s = "#{@file}: #{@message}"
    end
  end
end
