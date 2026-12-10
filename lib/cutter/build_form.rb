# frozen_string_literal: true

require_relative "build"
require_relative "prerelease"
require_relative "tag_form"

module Cutter
  class BuildForm < TagForm
    # A version, a hyphen, and a build number from 1: as a number of its own
    # after three numbers, or in ten digits after a prerelease part, as
    # Build writes it.
    BUILT = /#{NUMBERS}-[1-9]\d*|#{NUMBERS}-#{Prerelease::FORM}-(?!0{10})\d{10}/

    def initialize(mark: "v")
      super(mark:, versions: BUILT)
    end

    def version(name, prefix) = matched(name, prefix)&.then { Build.read(it) }

    def example = "0.4.0-1"
  end
end
