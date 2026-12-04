# frozen_string_literal: true

require_relative "../changelog"
require_relative "../checkout_file"
require_relative "../github/raw_text"
require_relative "disk_file"
require_relative "finding"

module Cutter
  module CommandLine
    class ChangelogLint
      NOT_UTF8 = "is not UTF-8; save it as UTF-8"

      def initialize(root, path)
        @file = CheckoutFile.new(root, path)
        @path = path
      end

      def findings = problems.map { Finding.new(@path, it) }

      private

      def problems
        problem = @file.problem
        problem ? [problem] : read
      end

      def read
        bytes = DiskFile.new(@file.place.to_s, @path).bytes
        # The release step reads a changelog with each byte that isn't UTF-8
        # replaced, and the record step writes none that isn't UTF-8.
        problems = Changelog.new(GitHub::RawText.new(bytes).to_s).problems
        bytes.dup.force_encoding(Encoding::UTF_8).valid_encoding? ? problems : [NOT_UTF8, *problems]
      end
    end
  end
end
