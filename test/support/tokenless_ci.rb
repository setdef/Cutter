# frozen_string_literal: true

require "support/settings_ci"

class TokenlessCI < SettingsCI
  def problem = "no token"
end
