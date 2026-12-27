# frozen_string_literal: true

require_relative "releases_output"

module Cutter
  class ArtifactStep
    def initialize(releases, kind, step)
      @releases = ReleasesOutput.new(releases).prefixed.map { |prefix, tag| kind.new(prefix, tag, step) }
    end

    def none? = @releases.empty?

    def run(artifact, publishing, told) = told.settle(@releases) { it.publish(artifact, publishing) }
  end
end
