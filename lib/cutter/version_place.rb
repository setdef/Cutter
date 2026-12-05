# frozen_string_literal: true

module Cutter
  class VersionPlace
    def initialize(text, at, size)
      # Bytes, so that a file that isn't UTF-8 is written as it was.
      @bytes = text.b
      @encoding = text.encoding
      @at = at
      @size = size
    end

    def version = @bytes.byteslice(@at, @size).to_s.force_encoding(Encoding::UTF_8)

    def written(version)
      "#{@bytes.byteslice(0, @at)}#{version}#{@bytes.byteslice((@at + @size)..)}".b.force_encoding(@encoding)
    end
  end
end
