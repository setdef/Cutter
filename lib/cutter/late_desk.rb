# frozen_string_literal: true

module Cutter
  class LateDesk
    def initialize(desk, late)
      @desk = desk
      @late = late
    end

    def settle(concerns, cleared, status) = @desk.settle([*concerns, *@late.concerns], cleared, status)
  end
end
