# frozen_string_literal: true

require_relative "series"
require_relative "tag"

module Cutter
  class StrayTag < Tag
    def initialize(name, prefixes)
      super(name)
      @prefixes = prefixes
    end

    def version = nil

    def problem = "#{self} starts with no package's tag prefix: #{Series.new(@prefixes, 'or')}"
  end
end
