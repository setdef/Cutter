# frozen_string_literal: true

require_relative "version"

module Cutter
  class Tag
    # \A and \z, not ^ and $, so that no line of a longer name can match.
    NAME = /\Av(?<version>\d+\.\d+\.\d+)\z/

    def initialize(name)
      @name = name
    end

    def version = NAME.match(@name)&.[](:version)&.then { Version.parse(it) }

    def problem
      "#{@name} is not v plus a version such as v0.4.0" unless version
    end

    def to_s = @name
  end
end
