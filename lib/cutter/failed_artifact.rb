# frozen_string_literal: true

require_relative "artifact"
require_relative "github/error"

module Cutter
  class FailedArtifact
    def initialize(name, github)
      @name = name
      @github = github
    end

    def problem
      # The download fails too when the run uploaded no such artifact, which
      # is the commit's fault. Any other failure is GitHub's.
      return Artifact.unuploaded(@name) unless @github.artifact_uploaded?(@name)

      raise GitHub::Error, "the artifact #{@name} could not be downloaded from this run"
    end

    def assets = {}
  end
end
