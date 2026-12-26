# frozen_string_literal: true

require_relative "stated_file"

module Cutter
  class StatedPlace
    def self.in(stated)
      stated.flat_map do |file|
        case file
        when StatedFile then file.places.map { new(file, it) }
        else []
        end
      end
    end

    def initialize(stated, place)
      @stated = stated
      @file = stated.file
      @place = place
    end

    # @dynamic stated, file
    attr_reader :stated, :file

    def key = [@file.path, @place.at]

    def version = @version ||= @file.read(@place)

    def above?(target) = (version || target) > target

    def to_s = "#{@file.path} states #{version} on line #{@place.line}"
  end
end
