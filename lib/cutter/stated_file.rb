# frozen_string_literal: true

require_relative "version"

module Cutter
  class StatedFile
    def initialize(file, text)
      @file = file
      @text = text
    end

    # @dynamic file
    attr_reader :file

    def version = (text = @text) && @file.stated(text)

    def states?(version) = (text = @text) ? @file.states?(text, version) : false

    def ahead_of?(other)
      # A file that states no readable version stands in for `other` itself,
      # so it is ahead of none.
      (reading || other) > other
    end

    def unreadable? = version ? !reading : false

    def reading = (text = @text) && @file.reading(text)

    def path = @file.path

    def pins(kept, claimed) = @file.pins(kept, claimed).map { StatedFile.new(it, @text) }

    def to_s
      text = @text or return "#{path} is not a file"

      stated = version
      stated ? "#{path} states #{stated}#{@file.where(text)}" : "#{path} has no line its declaration describes"
    end
  end
end
