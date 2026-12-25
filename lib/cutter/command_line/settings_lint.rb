# frozen_string_literal: true

require_relative "../unusable_settings"
require_relative "finding"
require_relative "place"
require_relative "yaml_places"

module Cutter
  module CommandLine
    class SettingsLint
      def self.of(source)
        # Settings Cutter can't use list no changelog, since the workflows
        # stop before they read one.
        case (settings = source.settings)
        when UnusableSettings
          new(source, [Finding.new(source.name, settings.problem, place(settings, source))], [])
        else new(source, [], settings.packages.to_a)
        end
      end

      def self.place(settings, source)
        # libyaml's place for text that isn't YAML, and otherwise the place
        # of the key path in the text, which has none for the whole file.
        line = settings.line
        line ? Place.new(line, settings.column) : YamlPlaces.new(source.text).at(settings.path&.steps.to_a)
      end

      def initialize(source, findings, projects)
        @source = source
        @findings = findings
        @projects = projects
      end

      # @dynamic findings, projects
      attr_reader :findings, :projects

      def changelogs = @projects.map(&:changelog)

      def problems(lockfiles)
        [*@findings, *@projects.each_with_index.flat_map { |project, index| left_out(lockfiles, project, index) }]
      end

      private

      def left_out(lockfiles, project, index)
        lockfiles.messages(project.declared_files).map do |message|
          Finding.new(@source.name, message, YamlPlaces.new(@source.text).at(project.version_files_steps(index)))
        end
      end
    end
  end
end
