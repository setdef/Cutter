# frozen_string_literal: true

require_relative "sought"
require_relative "version_file"

module Cutter
  class EntryName
    def initialize(declaration, place)
      paths = declaration["paths"]
      @place = place
      @pattern = paths || declaration.fetch("path")
      @whose = paths ? "paths are" : "path is"
      @declaration = declaration
    end

    # @dynamic pattern
    attr_reader :pattern

    def key = @place.to_s

    def steps = @place.steps

    def sought
      # A kind has its own lines, and every other entry gives its texts.
      return VersionFile.declared(@declaration).map { it.sought.to_s }.uniq.join("; ") if @declaration.key?("kind")

      Sought.new(@declaration.fetch("before"), @declaration.fetch("after"), @declaration["below"])
    end

    def to_s = "#{key}, whose #{@whose} #{@pattern},"
  end
end
