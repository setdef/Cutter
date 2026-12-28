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
      unusable || FileSettings.new(@yaml.document)
    end

    def problem = unusable&.problem

    private

    def unusable
      problem = @yaml.problem
      return UnusableSettings.new(problem, nil, @yaml.line, @yaml.column) if problem

      SettingsCheck.problem(@yaml.document)&.then { UnusableSettings.new(it.to_s, it.path) }
    end
  end
end
