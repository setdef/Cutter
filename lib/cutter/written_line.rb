# frozen_string_literal: true

require_relative "version"

module Cutter
  class WrittenLine
    def initialize(file, version)
      @file = file
      @version = version
    end

    def path = @file.path

    def raises?(text)
      # Only a version over a lower one is taken for Cutter's here. A
      # version commit that lowers a version Cutter wrote gets a CI run of
      # its own.
      version = Version.parse(@version)
      @file.states?(text, version) || @file.reading(text)&.<(version) || false
    end

    def written(text) = @file.written(text, Version.parse(@version))
  end
end
