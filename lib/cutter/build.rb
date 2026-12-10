# frozen_string_literal: true

require_relative "version"

module Cutter
  class Build < Version
    def self.read(text)
      declared, _, number = text.rpartition("-")
      new(Version.parse(declared), Integer(number, 10))
    end

    def initialize(declared, number)
      @declared = declared
      @number = number
      major, minor, patch, prerelease = declared.precedence
      super(major, minor, patch, prerelease.built(number))
    end

    def stated = @declared

    def next_build = Build.new(@declared, @number + 1)
  end
end
