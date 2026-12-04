# frozen_string_literal: true

require_relative "../step"
require_relative "printable"

module Cutter
  module CommandLine
    class Finding
      # GitHub decodes Step::ESCAPES in a workflow command's message, and
      # these too in the value of one of its properties, which a comma or a
      # colon would end.
      PROPERTY_ESCAPES = Step::ESCAPES.merge(":" => "%3A", "," => "%2C").freeze

      def initialize(file, message)
        @file = file
        @message = message
      end

      # @dynamic file, message
      attr_reader :file, :message

      def line(palette) = "#{palette.paint("#{Printable.name(@file)}:", :bold)} #{Printable.text(@message)}"

      def to_h = { file: @file, line: nil, column: nil, message: @message }

      def annotation
        "::error file=#{@file.gsub(/[%\r\n:,]/, PROPERTY_ESCAPES)}::#{@message.gsub(/[%\r\n]/, Step::ESCAPES)}"
      end
    end
  end
end
