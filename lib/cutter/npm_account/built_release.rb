# frozen_string_literal: true

require_relative "../folder"
require_relative "../npm/artifact"
require_relative "../npm/batch"

module Cutter
  module NpmAccount
    class BuiltRelease
      def initialize(runs, home, projects)
        @runs = runs
        @home = home
        @projects = projects
      end

      def packages
        built = @runs.newest(@projects).flat_map { |project, tag| built(tag).packages(project.line_prefix) }
        Npm::Batch.new(built).ordered
      end

      private

      def built(tag)
        # Several packages may come from one run.
        folder = File.join(@home.folder, "run-#{@runs.of(tag)}")
        @runs.download(tag, folder) unless Dir.exist?(folder)
        Npm::Artifact.new(@runs.artifact, Folder.new(folder))
      end
    end
  end
end
