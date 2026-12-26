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

    # @dynamic at
    attr_reader :at

    def version = @bytes.byteslice(@at, @size).to_s.force_encoding(Encoding::UTF_8)

    def line = ahead.count("\n") + 1

    def column
      # Counted in characters, as an editor counts them.
      ahead.rpartition("\n").last.force_encoding(Encoding::UTF_8).scrub.size + 1
    end

    def within(text) = VersionPlace.new(text, @at, @size)

    def written(version) = "#{ahead}#{version}#{@bytes.byteslice((@at + @size)..)}".b.force_encoding(@encoding)

    private

    def ahead = @bytes.byteslice(0, @at).to_s
  end
end
