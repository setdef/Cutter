# frozen_string_literal: true

module Cutter
  class DoubtfulPlaces
    def initialize(places)
      @places = places
    end

    NONE = new([]).freeze

    def said(version, short)
      return if @places.empty?

      "#{@places.join(', ')}, a version that Cutter wrote for a change that is gone, and Cutter can't tell that it " \
        "wrote it there, so it releases nothing from #{short}: write #{version} there, or put the place out of reach " \
        "of the version-files setting"
    end
  end
end
