# frozen_string_literal: true

require_relative "project"

module Cutter
  class Package < Project
    def initialize(prefix, changelog)
      super(changelog)
      @prefix = prefix
    end

    private

    # @dynamic prefix
    attr_reader :prefix
  end
end
