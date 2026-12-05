# frozen_string_literal: true

module Cutter
  class VersionAround
    # What a file may state as a version: a digit, then letters, digits,
    # and `.`, `+`, and `-`, as a SemVer version and a RubyGems one are.
    VERSION = /\A[0-9][0-9A-Za-z.+-]*\z/
    # The most bytes Cutter takes for one version. The search on a line
    # looks no further than this past each place the text before stands, so
    # a file from the caller's repository can't make it slow.
    LONGEST = 256

    # What a lockfile may name a package: Cargo's and PyPI's names are
    # letters, digits, `.`, `_`, and `-`, and start with a letter or digit.
    NAME = /\A[A-Za-z0-9][A-Za-z0-9._-]*\z/

    def initialize(before, after, value = VERSION)
      @before = before.b
      @after = after.b
      @value = value
    end

    def found(content)
      # A loop, not a recursion, since a line may hold the text before as
      # many times as the caller's file likes.
      starts(content).each do |start|
        size = length(content, start)
        return [start, size] if size && size <= LONGEST && @value.match?(content.byteslice(start, size).to_s)
      end
      nil
    end

    private

    def length(content, start)
      # An empty text after the version means that the version ends its line.
      return content.bytesize - start if @after.empty?

      content.byteslice(start, LONGEST + @after.bytesize).to_s.index(@after)
    end

    def starts(content)
      # An empty text before the version means that the version starts its
      # line.
      return [0].each if @before.empty?

      Enumerator.new do |starts|
        at = -1
        starts << (at + @before.bytesize) while (at = content.index(@before, at + 1))
      end
    end
  end
end
