# frozen_string_literal: true

require_relative "named_text"
require_relative "version_around"
require_relative "version_line"
require_relative "version_section"

module Cutter
  class NamedAround < VersionAround
    def initialize(before, after)
      @first = before
      @last = after
      super(before.to_s, after.to_s)
    end

    private

    def span(content, start)
      super&.then { |at, size| [at, size] if whole?(content, at, at + size) }
    end

    def whole?(content, start, finish)
      @first.whole?(content, start - @first.to_s.bytesize) && @last.whole?(content, finish)
    end
  end

  class NamedSection < VersionSection
    def initialize(below)
      @name = below
      super(below.to_s)
    end

    private

    def begins?(line) = super && @name.whole?(line, 0)
  end

  class NamedLine < VersionLine
    def initialize(texts, name)
      before = NamedText.new(texts.fetch("before"), name)
      after = NamedText.new(texts.fetch("after"), name)
      below = texts["below"]&.then { NamedText.new(it, name) }
      super(before: before.to_s, after: after.to_s, below: below&.to_s)
      @around = NamedAround.new(before, after)
      @section = NamedSection.new(below) if below
    end
  end
end
