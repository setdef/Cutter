# frozen_string_literal: true

require_relative "artifact"

module Cutter
  class WholeArtifact
    def initialize(github)
      @github = github
    end

    def of(name, folder, _project) = Artifact.new(name, folder, @github)
  end
end
