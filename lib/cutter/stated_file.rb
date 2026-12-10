# frozen_string_literal: true

require_relative "version"

module Cutter
  class StatedFile
    # A version that a file states, which Cutter compares only when it is
    # three numbers: it can't tell whether any other text is higher.
    THREE_NUMBERS = /\A\d+\.\d+\.\d+\z/

    def initialize(file, text)
      @file = file
      @text = text
    end

    # @dynamic file
    attr_reader :file

    def version = (text = @text) && @file.stated(text)

    def ahead_of?(other)
      # A file that states no readable version stands in for `other` itself,
      # so it is ahead of none.
      (reading || other) > other
    end

    def unreadable? = version ? !reading : false

    def to_s
      path = @file.path
      return "#{path} is not a file" unless @text

      stated = version
      stated ? "#{path} states #{stated}" : "#{path} has no line its declaration describes"
    end

    private

    def reading = (stated = version) && (Version.parse(stated) if THREE_NUMBERS.match?(stated))
  end
end
