# frozen_string_literal: true

require_relative "github/release_file"
require_relative "released_gem"

module Cutter
  class ListedRelease
    def initialize(release, version)
      @assets = release.fetch("assets")
      @version = version
    end

    # @dynamic version
    attr_reader :version

    def gems = ReleasedGem.of(version, files).select(&:named?)

    private

    def files = @assets.map { GitHub::ReleaseFile.from(it) }.select(&:gem?)
  end
end
