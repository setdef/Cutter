# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class JudgedFiles < StatedFiles
    def initialize(commit, stated, persons)
      reading = -> { stated }
      super(commit, &reading)
      doubtful, @ahead = persons
      @doubtful = DoubtfulPlaces.new(doubtful)
    end

    # @dynamic doubtful
    attr_reader :doubtful

    def ahead_of(_version) = @ahead.map(&:stated).uniq
  end
end
