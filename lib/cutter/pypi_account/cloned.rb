# frozen_string_literal: true

require_relative "../command_line/disk_file"
require_relative "../pypi/wheel"
require_relative "../version_line"

module Cutter
  module PyPIAccount
    class Cloned
      MANIFEST = "pyproject.toml"
      # Where `fledge build` and `uv build` write a project's wheels.
      FOLDER = "dist"

      def initialize(project)
        @project = project
        @stated = VersionLine.new(below: "[project]", before: 'name = "', after: '"', value: PyPI::Wheel::PROJECT)
      end

      def names
        name = stated
        name ? [name] : built
      end

      private

      def stated
        path = File.join(@project.root, MANIFEST)
        return unless File.file?(path)

        @stated.stated(CommandLine::DiskFile.new(path, MANIFEST).text)&.then { PyPI::Wheel.normal(it) }
      end

      def built
        # A build from before the project had another name may still be there.
        wheels = Dir.glob("*.whl", base: File.join(@project.root, FOLDER)).sort.map { PyPI::Wheel.new(it) }
        wheels.reject(&:fault).map(&:project).uniq.select { current?(it) }
      end

      def current?(name) = [name, name.tr("-", "_")].any? { @project.names?(it) }
    end
  end
end
