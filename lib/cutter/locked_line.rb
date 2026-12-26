# frozen_string_literal: true

require_relative "version_line"

module Cutter
  class LockedLine < VersionLine
    def self.of(texts, spelling)
      before, pin, after = texts.values_at("before", "pin", "after").map(&:to_s)
      new(before.to_s, pin.to_s, after.to_s, spelling)
    end

    def initialize(before, pin, after, spelling)
      super(before:, after:, spelling:)
      @pin = VersionLine.new(before: pin, after:, spelling:)
    end

    def pins = [@pin]
  end
end
