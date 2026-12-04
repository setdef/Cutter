# frozen_string_literal: true

module Cutter
  class LinePlace
    def initialize(old, new)
      @old = old
      @new = new
    end

    # @dynamic old, new
    attr_reader :old, :new

    def after_both = LinePlace.new(@old + 1, @new + 1)

    def after_old = LinePlace.new(@old + 1, @new)

    def after_new = LinePlace.new(@old, @new + 1)
  end
end
