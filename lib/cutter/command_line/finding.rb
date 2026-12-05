# frozen_string_literal: true

require_relative "../step"
require_relative "place"
require_relative "printable"

module Cutter
  module CommandLine
    class Finding
      # GitHub decodes Step::ESCAPES in a workflow command's message, and
      # these too in the value of one of its properties, which a comma or a
      # colon would end.
      PROPERTY_ESCAPES = Step::ESCAPES.merge(":" => "%3A", "," => "%2C").freeze

      def initialize(file, message, place = Place.new)
        @file = file
        @message = message
        @place = place
      end

      # @dynamic file, message
      attr_reader :file, :message

      def line(palette)
        "#{palette.paint("#{Printable.name(@file)}#{@place.text}:", :bold)} #{Printable.text(@message)}"
      end

      def to_h = { file: @file, **@place.to_h, message: @message }

      def annotation
        "::error file=#{@file.gsub(/[%\r\n:,]/, PROPERTY_ESCAPES)}#{@place.annotation}::" \
          "#{@message.gsub(/[%\r\n]/, Step::ESCAPES)}"
      end
    end
  end
end
