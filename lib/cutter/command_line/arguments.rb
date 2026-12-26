# frozen_string_literal: true

module Cutter
  module CommandLine
    class Arguments
      def initialize(locale)
        @locale = locale
      end

      def read(words)
        # With no locale, Ruby takes a word for US-ASCII, though a terminal or
        # a script wrote its bytes as UTF-8. With any other, the bytes are in
        # the locale's encoding, such as a Windows code page.
        unnamed = @locale == Encoding::US_ASCII
        words.map { unnamed ? it.dup.force_encoding(Encoding::UTF_8) : it.encode(Encoding::UTF_8) }
      end
    end
  end
end
