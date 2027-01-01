# frozen_string_literal: true

module Cutter
  module CommandLine
    class FileSize
      KILOBYTE = 1000
      MEGABYTE = 1_000_000

      def initialize(bytes)
        @bytes = bytes
      end

      def to_s
        return format("%.1f MB", @bytes.fdiv(MEGABYTE)) if @bytes >= MEGABYTE

        "#{@bytes.ceildiv(KILOBYTE)} kB"
      end
    end
  end
end
