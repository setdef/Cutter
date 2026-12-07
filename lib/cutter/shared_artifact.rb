# frozen_string_literal: true

require_relative "package_artifact"
require_relative "package_files"

module Cutter
  class SharedArtifact
    def initialize(packages, github)
      @packages = packages
      @github = github
    end

    def of(name, folder, project)
      # Several packages released from one run share the one artifact, and
      # each takes the files under its tag prefix.
      PackageArtifact.new(name, PackageFiles.new(folder, @packages, project.line_prefix), @github)
    end
  end
end
