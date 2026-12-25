# frozen_string_literal: true

require_relative "version_line"
require_relative "version_section"

module Cutter
  class OptionalSectionLine < VersionLine
    def initialize(before:, after:, below:, spelling:)
      super
      @section = VersionSection::Optional.new(below)
    end
  end
end
