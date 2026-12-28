# frozen_string_literal: true

require_relative "../unusable_settings"
require_relative "refusal"
require_relative "settings_sources"

module Cutter
  module CommandLine
    class LocalProjects
      def initialize(root)
        @source = SettingsSources.at(root)
      end

      def to_a = settings.packages.to_a

      def winget = settings.winget

      def settings
        case (settings = @source.settings)
        when UnusableSettings
          raise Refusal, "Cutter can't use #{@source.name}: #{settings.problem}; run cutter lint"
        else settings
        end
      end
    end
  end
end
