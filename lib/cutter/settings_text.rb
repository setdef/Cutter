# frozen_string_literal: true

require_relative "file_settings"
require_relative "settings_check"
require_relative "settings_yaml"
require_relative "unusable_settings"

module Cutter
  class SettingsText
    def initialize(text)
      @yaml = SettingsYaml.new(text)
    end

    def settings
      problem = @yaml.problem
      problem ? UnusableSettings.new(problem, nil, @yaml.line, @yaml.column) : checked(@yaml.document)
    end

    private

    def checked(document)
      SettingsCheck.problem(document)&.then { UnusableSettings.new(it.to_s, it.path) } || FileSettings.new(document)
    end
  end
end
