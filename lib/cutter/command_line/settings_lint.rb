# frozen_string_literal: true

require_relative "../unusable_settings"
require_relative "finding"
require_relative "kept_lint"
require_relative "place"
require_relative "yaml_places"

module Cutter
  module CommandLine
    class SettingsLint
      def self.of(source, checkout)
        # Settings Cutter can't use list no changelog, since the workflows
        # stop before they read one.
        case (settings = source.settings)
        when UnusableSettings
          new(source, [Finding.new(source.name, settings.problem, place(settings, source))], [], checkout)
        else new(source, [], settings.packages.to_a, checkout)
        end
      end

      def self.place(settings, source)
        # libyaml's place for text that isn't YAML, and otherwise the place
        # of the key path in the text, which has none for the whole file.
        line = settings.line
        line ? Place.new(line, settings.column) : YamlPlaces.new(source.text).at(settings.path&.steps.to_a)
      end

      def initialize(source, findings, projects, checkout)
        @source = source
        @findings = findings
        @projects = projects
        @kept = KeptLint.new(projects, checkout)
      end

      # @dynamic kept
      attr_reader :kept

      def changelogs = @projects.map(&:changelog)

      def problems
        places = YamlPlaces.new(@source.text)
        [*@findings, *@kept.problems.map { |words, steps| Finding.new(@source.name, words, places.at(steps)) }]
      end
    end
  end
end
