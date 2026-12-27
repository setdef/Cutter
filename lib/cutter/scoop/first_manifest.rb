# frozen_string_literal: true

require "json"
require_relative "../recipes/program_archives"
require_relative "manifest"

module Cutter
  module Scoop
    class FirstManifest
      # Scoop's names for the processors of the archives that Fledge builds
      # for Windows, by the end of their names.
      ARCHITECTURES = { "x64-mingw-ucrt" => "64bit", "aarch64-mingw-ucrt" => "arm64" }.freeze
      FORM = /\A(?<program>[A-Za-z][\w.+-]*?)-(?<platform>#{Regexp.union(ARCHITECTURES.keys)})\.zip\z/
      # What Scoop writes for a license that nobody states.
      UNKNOWN = "Unknown"

      def self.all(project, release)
        programs(release).map { |program, platforms| new(project, release, program, platforms) }
      end

      def self.programs(release)
        pairs = Recipes::ProgramArchives.new(release, FORM).unversioned.map { it.values_at(:program, :platform).map(&:to_s) }
        pairs.group_by(&:first).transform_values { |found| found.map(&:last) }
      end

      def initialize(project, release, program, platforms)
        @project = project
        @release = release
        @program = program
        @platforms = ARCHITECTURES.slice(*(ARCHITECTURES.keys & platforms))
      end

      def manifest(folder)
        path = [*folder, "#{@program.downcase}.json"].join("/")
        Manifest.new(path, "#{JSON.pretty_generate(content, indent: '    ')}\n")
      end

      private

      def content
        { "version" => @release.version.to_s, **description, "homepage" => @project.page,
          "license" => @project.license || UNKNOWN, "architecture" => downloads, "bin" => "#{@program}.exe" }
      end

      def description
        given = @project.description
        given.empty? ? {} : { "description" => given }
      end

      def downloads
        @platforms.to_h { |platform, architecture| [architecture, download("#{@program}-#{platform}")] }
      end

      def download(folder)
        file = "#{folder}.zip"
        # The archive's one top folder has its name.
        { "url" => "#{@project.folder_of(@release.tag)}/#{file}", "hash" => @release.digest(file),
          "extract_dir" => folder }
      end
    end
  end
end
