# frozen_string_literal: true

require_relative "tag"

module Cutter
  class PackageTag < Tag
    def release_branch = super&.then { "#{prefix}#{it}" }

    def off_branch
      trunk = branches.trunk
      return "on neither #{trunk} nor #{release_branch}" if release_branch

      "not on #{trunk}, and Cutter releases a package's tag from a release branch only for a patch"
    end

    def moves_stable? = false

    def latest?(tags)
      # GitHub has one latest release for the whole repository, and the
      # versions of two packages can't be compared, so the newest release of
      # any package is the latest, as GitHub makes it. Only a patch of a
      # package's older line below 1.0.0 leaves the mark where it is.
      version&.stable? || super
    end

    def uncalled(news, called) = "#{news} calls for #{lead}#{called}, not #{self}"
  end
end
