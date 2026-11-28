# frozen_string_literal: true

module Cutter
  module GitHub
    class FileContent
      def initialize(found)
        @found = found
      end

      def text
        # GitHub's contents API gives a file's bytes in Base64, and no content
        # for a folder (a list), a symbolic link to no file, or a submodule.
        bytes = Hash.try_convert(@found)&.[]("content")&.unpack1("m")
        bytes&.force_encoding(Encoding::UTF_8)&.scrub
      end
    end
  end
end
