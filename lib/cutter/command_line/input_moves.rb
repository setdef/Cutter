# frozen_string_literal: true

require_relative "../build_cop/file_settings"
require_relative "../file_settings"
require_relative "caller_input"

module Cutter
  module CommandLine
    class InputMoves
      # The order of the settings in the file, as the reference lists them.
      ORDER = %w[changelog packages title record-command release-without-tag].freeze

      # The keys of the settings init writes: the release settings, then the
      # build cop's under its own key.
      WRITTEN = [*ORDER, "build-cop"].freeze

      # The value of each setting a file leaves out.
      DEFAULTS = FileSettings::DEFAULTS.merge("packages" => Array.new(0)).freeze

      def initialize(inputs)
        @inputs = inputs
      end

      def deleted = @inputs.reject { stuck?(it) }

      def kept = @inputs.select { stuck?(it) }

      def values
        release = settled(ORDER, DEFAULTS)
        cop = settled(BuildCop::FileSettings::DEFAULTS.keys, BuildCop::FileSettings::DEFAULTS)
        cop.empty? ? release : release.merge("build-cop" => cop)
      end

      def blocker = @inputs.find(&:reason)&.blocking

      private

      def stuck?(input) = @inputs.any? { it.reason && it.release? == input.release? }

      def settled(keys, defaults)
        given = deleted.group_by(&:key)
        keys.filter_map { |key| given[key]&.then { [key, CallerInput.agreed(it)] } }.to_h
            .reject { |key, value| defaults[key] == value }
      end
    end
  end
end
