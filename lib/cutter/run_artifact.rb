# frozen_string_literal: true

require_relative "artifact"
require_relative "folder"
require_relative "no_artifact"
require_relative "package_artifact"
require_relative "package_files"

module Cutter
  class RunArtifact
    def initialize(env, github)
      @name = env.fetch("CUTTER_ARTIFACT")
      @folder = Folder.new(env.fetch("CUTTER_ARTIFACT_PATH"))
      @packages = env.settings.packages
      @github = github
    end

    def of(project)
      return NoArtifact.new if @name.empty?

      prefix = project.line_prefix
      return Artifact.new(@name, @folder, @github) if prefix.empty?

      # The packages of a repository share the one artifact, and each takes the
      # files under its tag prefix.
      PackageArtifact.new(@name, PackageFiles.new(@folder, @packages, prefix), @github)
    end
  end
end
