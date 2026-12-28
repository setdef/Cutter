# frozen_string_literal: true

require_relative "../file_settings"
require_relative "../unusable_settings"
require_relative "refusal"
require_relative "settings_sources"
require_relative "workflow_calls"

module Cutter
  module CommandLine
    class LocalProjects
      def initialize(root)
        @root = root
        @source = SettingsSources.at(root)
      end

      def to_a = settings.packages.to_a

      def winget = settings.winget

      private

      def settings
        case (settings = @source.settings)
        when UnusableSettings
          raise Refusal, "Cutter can't use #{@source.name}: #{settings.problem}; run cutter lint"
        else settings.release? ? settings : given(settings)
        end
      end

      def given(file)
        # The workflows read their inputs when the file holds none of the
        # settings that the inputs give.
        FileSettings.new(file.beyond([]).merge(WorkflowCalls.new(@root).moves.values))
      end
    end
  end
end
