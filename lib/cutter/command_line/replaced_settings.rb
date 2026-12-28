# frozen_string_literal: true

require_relative "../settings_text"
require_relative "../unusable_settings"
require_relative "input_moves"
require_relative "package_files"
require_relative "refusal"

module Cutter
  module CommandLine
    class ReplacedSettings
      def initialize(target)
        @target = target
      end

      def kept(written)
        text = @target.text
        return written unless text

        case (settings = SettingsText.new(text).settings)
        when UnusableSettings then raise Refusal.replaced(@target.name, settings.problem)
        else PackageFiles.new(settings.beyond(InputMoves::WRITTEN - ["packages"]), written).to_h
        end
      end
    end
  end
end
