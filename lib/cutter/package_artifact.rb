# frozen_string_literal: true

require_relative "artifact"

module Cutter
  class PackageArtifact
    def initialize(name, files, github)
      @name = name
      @files = files
      @artifact = Artifact.new(name, files, github)
    end

    def problem = stray_problem || unclaimed_problem || @artifact.problem

    def assets = @artifact.assets

    private

    def stray_problem
      # Cutter can't tell whose release such a file belongs in.
      path = @files.stray
      return unless path

      "the artifact #{@name} holds #{path}, which is under no package's tag prefix: put each package's files in a " \
        "folder of the artifact named by its tag prefix"
    end

    def unclaimed_problem
      "the artifact #{@name} holds no file under #{@files.prefix}" if @files.any? && @files.paths.empty?
    end
  end
end
