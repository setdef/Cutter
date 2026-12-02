# frozen_string_literal: true

require_relative "project"
require_relative "stray_tag"

module Cutter
  class Strays < Project
    def initialize(changelog, prefixes)
      super(changelog)
      @prefixes = prefixes
    end

    def tag(name) = StrayTag.new(name, @prefixes)
  end
end
