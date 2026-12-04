# frozen_string_literal: true

require_relative "file_settings"
require_relative "settings_check"
require_relative "settings_yaml"

module Cutter
  class SettingsFile
    PATH = ".config/cutter.yml"

    def initialize(text, commit)
      @yaml = SettingsYaml.new(text)
      @commit = commit
    end

    def settings
      problem = @yaml.problem
      problem ? unusable(problem) : checked(@yaml.document)
    end

    private

    def checked(document) = SettingsCheck.problem(document)&.then { unusable(it) } || FileSettings.new(document)

    def unusable(problem)
      # The empty `build-cop` mapping makes the build cop read the file, and stop at its problem.
      FileSettings.new({ "build-cop" => {} }, problem: "Cutter can't use #{PATH} at #{@commit[0, 7]}: #{problem}")
    end
  end
end
