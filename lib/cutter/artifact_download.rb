# frozen_string_literal: true

require_relative "folder"
require_relative "partial_folder"

module Cutter
  class ArtifactDownload
    def initialize(env)
      @env = env
    end

    def failed? = @env.fetch("CUTTER_ARTIFACT_DOWNLOAD") == "failure"

    def folder
      path = @env.fetch("CUTTER_ARTIFACT_PATH")
      folder = Folder.new(path)
      # A folder with nothing in it may also be what a run that uploaded no
      # such artifact leaves, which reads as such.
      return folder unless failed? && !folder.paths.empty?

      PartialFolder.new(path, @env.fetch("CUTTER_ARTIFACT"))
    end
  end
end
