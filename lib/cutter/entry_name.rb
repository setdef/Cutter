# frozen_string_literal: true

module Cutter
  class EntryName
    def initialize(declaration, place)
      paths = declaration["paths"]
      @place = place
      @pattern = paths || declaration.fetch("path")
      @whose = paths ? "paths are" : "path is"
    end

    # @dynamic pattern
    attr_reader :pattern

    def key = @place.to_s

    def steps = @place.steps

    def to_s = "#{key}, whose #{@whose} #{@pattern},"
  end
end
