# frozen_string_literal: true

require_relative "project"

module Cutter
  class Package < Project
    def initialize(prefix, changelog)
      super(changelog)
      @prefix = prefix
    end

    # @dynamic prefix
    attr_reader :prefix

    def claims?(name) = name.start_with?(@prefix)
  end
end
