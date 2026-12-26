# frozen_string_literal: true

require_relative "version"

module Cutter
  class StatedFile
    def initialize(file, text, declaration = file)
      @file = file
      @text = text
      @declaration = declaration
    end

    # @dynamic file, declaration
    attr_reader :file, :declaration

    def of(entry) = StatedFile.new(@file, @text, entry)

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

    def places = @file.places(@text.to_s)

    def spots = places.map(&:at)

    def within?(others) = spots.any? && (spots - others.flat_map(&:spots)).empty?

    def pins(kept, claims) = @file.pins(kept, claims.files(path)).map { StatedFile.new(it, @text) }

    def to_s
      text = @text or return "#{path} is not a file"

      stated = version
      stated ? "#{path} states #{stated}#{@file.where(text)}" : "#{path} has no line its declaration describes"
    end
  end
end
