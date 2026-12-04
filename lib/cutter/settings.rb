# frozen_string_literal: true

require_relative "input_settings"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  module Settings
    def self.read(env, github) = file(env, github) || inputs(env)

    def self.file(env, github)
      # The commit the run is for, through the contents endpoint, as the
      # changelog is read: nothing of the caller's is checked out before the
      # record step.
      commit = env.fetch("GITHUB_SHA")
      text = github.file(SettingsFile::PATH, commit)
      SettingsFile.new(text, commit).settings if text
    end

    def self.inputs(env)
      settings = InputSettings.new(env)
      settings.problem&.then { UnusableSettings.new(it) } || settings
    end
  end
end
