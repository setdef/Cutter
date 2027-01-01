# frozen_string_literal: true

require_relative "artifact"
require_relative "artifact_download"
require_relative "failed_artifact"
require_relative "no_artifact"
require_relative "package_artifact"
require_relative "package_files"

module Cutter
  class RunArtifact
    def initialize(env, github)
      @name = env.fetch("CUTTER_ARTIFACT")
      @download = ArtifactDownload.new(env)
      @packages = env.settings.packages
      @github = github
    end

    def of(project)
      return NoArtifact.new if @name.empty?
      # None of the files that arrived goes out, whoever's they are.
      return FailedArtifact.new(@name, @github) if @download.failed?

      arrived(project.line_prefix)
    end

    private

    def arrived(prefix)
      folder = @download.folder
      return Artifact.new(@name, folder, @github) if prefix.empty?

      # The packages of a repository share the one artifact, and each takes the
      # files under its tag prefix.
      PackageArtifact.new(@name, PackageFiles.new(folder, @packages, prefix), @github)
    end
  end
end
