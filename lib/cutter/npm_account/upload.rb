# frozen_string_literal: true

require_relative "../command_line/file_size"

module Cutter
  module NpmAccount
    class Upload
      def initialize(path)
        @path = path
      end

      def to_s
        # Only the end of the path to a package says anything to a person.
        "#{File.basename(@path)} (#{CommandLine::FileSize.new(File.size(@path))})"
      end
    end
  end
end
