# frozen_string_literal: true

require_relative "../changelog"
require_relative "../checkout_file"
require_relative "../github/raw_text"
require_relative "disk_file"
require_relative "finding"
require_relative "place"

module Cutter
  module CommandLine
    class ChangelogLint
      NOT_UTF8 = "is not UTF-8; save it as UTF-8"

      def initialize(root, path)
        @file = CheckoutFile.new(root, path)
        @path = path
      end

      def findings
        problem = @file.problem
        problem ? [Finding.new(@path, problem)] : read
      end

      private

      def read
        bytes = DiskFile.new(@file.place.to_s, @path).bytes
        found = located(bytes)
        bytes.dup.force_encoding(Encoding::UTF_8).valid_encoding? ? found : [Finding.new(@path, NOT_UTF8), *found]
      end

      def located(bytes)
        # The release step reads a changelog with each byte that isn't UTF-8
        # replaced, and the record step writes none that isn't UTF-8.
        problems = Changelog.new(GitHub::RawText.new(bytes).to_s).located_problems
        # The reader finds a heading and an entry at the start of a line, so
        # a problem with a line is at its column 1.
        problems.map { Finding.new(@path, it.message, Place.start_of(it.line)) }
      end
    end
  end
end
