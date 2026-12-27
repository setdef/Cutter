# frozen_string_literal: true

require_relative "npm_release"
require_relative "releases_output"

module Cutter
  class NpmStep
    def initialize(releases, step)
      @releases = ReleasesOutput.new(releases).prefixed.map { |prefix, tag| NpmRelease.new(prefix, tag, step) }
    end

    def none? = @releases.empty?

    def run(artifact, publishing, told)
      # Every release is judged before the first package goes out, and they
      # all go out together.
      shipments = @releases.to_h { [it, it.load(artifact, publishing)] }
      publishing.ship(shipments.values)
      told.settle(@releases) { shipments.fetch(it).problems }
    end
  end
end
