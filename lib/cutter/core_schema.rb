# frozen_string_literal: true

module Cutter
  module CoreSchema
    WORDS = {
      "null" => nil, "Null" => nil, "NULL" => nil, "~" => nil, "" => nil,
      "true" => true, "True" => true, "TRUE" => true,
      "false" => false, "False" => false, "FALSE" => false,
      ".inf" => Float::INFINITY, ".Inf" => Float::INFINITY, ".INF" => Float::INFINITY,
      "+.inf" => Float::INFINITY, "+.Inf" => Float::INFINITY, "+.INF" => Float::INFINITY,
      "-.inf" => -Float::INFINITY, "-.Inf" => -Float::INFINITY, "-.INF" => -Float::INFINITY,
      ".nan" => Float::NAN, ".NaN" => Float::NAN, ".NAN" => Float::NAN
    }.freeze

    def self.plain(text)
      WORDS.fetch(text) { Numeral.new(text).value || text }
    end

    class Radix
      def initialize(prefix, base, digits)
        @prefix = prefix
        @base = base
        @digits = digits
      end

      def numeral?(text)
        !text.empty? && text.each_char.all? { @digits.include?(it) }
      end

      def integer(text)
        digits = text.delete_prefix(@prefix)
        Integer(digits, @base) if text.start_with?(@prefix) && numeral?(digits)
      end
    end

    DECIMAL = Radix.new("", 10, "0123456789")
    OCTAL = Radix.new("0o", 8, "01234567")
    HEXADECIMAL = Radix.new("0x", 16, "0123456789abcdefABCDEF")

    class Numeral
      def initialize(text)
        @text = text
        @magnitude = text.start_with?("+", "-") ? text[1..].to_s : text
      end

      def value
        OCTAL.integer(@text) || HEXADECIMAL.integer(@text) || decimal
      end

      def integer?
        DECIMAL.numeral?(@magnitude)
      end

      private

      def decimal
        return Integer(@text, 10) if integer?

        Float(@text) if fraction?
      end

      def fraction?
        mantissa, marker, exponent = @magnitude.partition(@magnitude.include?("E") ? "E" : "e")
        whole, _point, part = mantissa.partition(".")
        DECIMAL.numeral?(whole + part) && (marker.empty? || Numeral.new(exponent).integer?)
      end
    end
  end
end
