# frozen_string_literal: true

require "English"
require_relative "../github/raw_text"
require_relative "refusal"

module Cutter
  module CommandLine
    class DiskFile
      def initialize(path, name)
        @path = path
        @name = name
      end

      def bytes
        File.binread(@path)
      rescue SystemCallError
        raise Refusal.unreadable(@name, $ERROR_INFO)
      end

      def text
        # The workflows read a file from the caller's repository through
        # GitHub's API, with each byte that isn't UTF-8 replaced.
        GitHub::RawText.new(bytes).to_s
      end
    end
  end
end
