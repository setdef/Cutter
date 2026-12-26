# frozen_string_literal: true

require_relative "settings_text"
require_relative "unusable_settings"

module Cutter
  class SettingsFile
    PATH = ".config/cutter.yml"

    def initialize(text, place)
      @text = SettingsText.new(text)
      @place = place
    end

    def settings
      case (read = @text.settings)
      when UnusableSettings then read.within("Cutter can't use #{PATH} #{@place}: ")
      else read
      end
    end
  end
end
