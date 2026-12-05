# frozen_string_literal: true

require_relative "../settings_text"
require_relative "../unusable_settings"
require_relative "input_moves"
require_relative "refusal"

module Cutter
  module CommandLine
    class ReplacedSettings
      def initialize(target)
        @target = target
      end

      def others
        text = @target.text
        return {} unless text

        case (settings = SettingsText.new(text).settings)
        when UnusableSettings then raise Refusal.replaced(@target.name, settings.problem)
        else settings.beyond(InputMoves::WRITTEN)
        end
      end
    end
  end
end
