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
      return arrived unless failed?
      # A run that uploaded no such artifact fails the download too, and
      # leaves the folder empty.
      return arrived if arrived.paths.empty? && unuploaded?

      unread(undownloaded)
    end

    def preview_folder
      return folder unless failed? && arrived.paths.empty?

      unread("#{undownloaded}, or this run didn't upload it")
    end

    private

    def unuploaded?
      # A second step asks for the artifact by `pattern`, which succeeds with
      # nothing when no artifact matches.
      @env.fetch("CUTTER_ARTIFACT_PROBE") == "success" &&
        Folder.new(@env.fetch("CUTTER_ARTIFACT_PROBE_PATH")).paths.empty?
    end

    def arrived = @arrived ||= Folder.new(path)

    def path = @env.fetch("CUTTER_ARTIFACT_PATH")

    def unread(problem) = PartialFolder.new(path, problem)

    def undownloaded = "the artifact #{@env.fetch('CUTTER_ARTIFACT')} could not be downloaded from this run"
  end
end
