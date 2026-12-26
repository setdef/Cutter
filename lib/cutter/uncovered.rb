# frozen_string_literal: true

module Cutter
  class Uncovered
    def initialize(entry, words)
      @entry = entry
      @words = words
    end

    # @dynamic entry
    attr_reader :entry

    def file = nil

    def path = nil

    def version = nil

    def reading = nil

    def places = []

    def spots = []

    def within?(_others) = false

    def pins(_kept, _claims) = []

    def states?(_version) = false

    def ahead_of?(_other) = false

    def unreadable? = false

    def to_s = @words
  end
end
