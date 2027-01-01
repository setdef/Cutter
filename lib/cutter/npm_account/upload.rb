# frozen_string_literal: true

require_relative "../command_line/file_size"

module Cutter
  module NpmAccount
    class Upload
      # The bytes that a slow connection sends in a millisecond: 20 kB a second.
      PACE = 20

      def initialize(path)
        @path = path
      end

      def to_s
        # Only the end of the path to a package says anything to a person.
        "#{File.basename(@path)} (#{CommandLine::FileSize.new(size)})"
      end

      def time
        # npm puts a package into JSON as Base64, 4 bytes for every 3.
        (size.ceildiv(3) * 4).ceildiv(PACE)
      end

      private

      def size = File.size(@path)
    end
  end
end
