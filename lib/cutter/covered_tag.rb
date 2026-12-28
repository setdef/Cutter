# frozen_string_literal: true

module Cutter
  class CoveredTag
    def initialize(tagging, requests)
      @tagging = tagging
      @requests = requests
    end

    def tagged = @tagging.tagged

    def make
      # Other workflows use the same allowance, so what is left is looked at
      # right before the tag, which uses its version up when no release
      # follows.
      @requests.hold || @tagging.make || @requests.take
    end
  end
end
