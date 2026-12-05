# frozen_string_literal: true

require_relative "settings_text"
require_relative "unusable_settings"

module Cutter
  class SettingsFile
    PATH = ".config/cutter.yml"

    def initialize(text, commit)
      @text = SettingsText.new(text)
      @commit = commit
    end

    def settings
      case (read = @text.settings)
      when UnusableSettings then read.within("Cutter can't use #{PATH} at #{@commit[0, 7]}: ")
      else read
      end
    end
  end
end
