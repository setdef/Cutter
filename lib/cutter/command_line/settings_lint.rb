# frozen_string_literal: true

require_relative "../unusable_settings"
require_relative "finding"

module Cutter
  module CommandLine
    class SettingsLint
      def self.of(source)
        # Settings Cutter can't use list no changelog, since the workflows
        # stop before they read one.
        case (settings = source.settings)
        when UnusableSettings then new([Finding.new(source.name, settings.problem)], [])
        else new([], settings.packages.to_a.map(&:changelog))
        end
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
