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
        when UnusableSettings then new([Finding.new(source.name, settings.problem, place(settings, source))], [])
        else new([], settings.packages.to_a.map(&:changelog))
        end
      end

      def self.place(settings, source)
        # libyaml's place for text that isn't YAML, and otherwise the place
        # of the key path in the text, which has none for the whole file.
        line = settings.line
        line ? Place.new(line, settings.column) : YamlPlaces.new(source.text).at(settings.path&.steps.to_a)
      end

      def initialize(findings, changelogs)
        @findings = findings
        @changelogs = changelogs
      end

      # @dynamic findings, changelogs
      attr_reader :findings, :changelogs
    end
  end
end
