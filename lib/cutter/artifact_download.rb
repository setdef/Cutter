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
      # A folder with nothing in it may also be what a run that uploaded no
      # such artifact leaves, which reads as such.
      failed? && !arrived.paths.empty? ? unread(undownloaded) : arrived
    end

    def preview_folder
      return folder unless failed? && arrived.paths.empty?

      unread("#{undownloaded}, or this run didn't upload it")
    end

    private

    def arrived = @arrived ||= Folder.new(path)

    def path = @env.fetch("CUTTER_ARTIFACT_PATH")

    def unread(problem) = PartialFolder.new(path, problem)

    def undownloaded = "the artifact #{@env.fetch('CUTTER_ARTIFACT')} could not be downloaded from this run"
  end
end
