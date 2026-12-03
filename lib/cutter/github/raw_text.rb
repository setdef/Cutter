# frozen_string_literal: true

module Cutter
  module GitHub
    class RawText
      def initialize(bytes)
        @bytes = bytes
      end

      def to_s = @bytes.dup.force_encoding(Encoding::UTF_8).scrub
    end
  end
end
