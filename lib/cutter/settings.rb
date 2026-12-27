# frozen_string_literal: true

require_relative "file_only_settings"
require_relative "input_settings"
require_relative "run_settings"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  module Settings
    def self.read(env, github) = from(env, RunSettings.new(env, github).in(file(env, github)))

    def self.from(env, file)
      case file
      when UnusableSettings then file
      # A file with none of the release and version workflows' settings says
      # nothing of them, so their inputs stand, as with no file.
      else (file if file&.release?) || beside(env, file)
      end
    end

    def self.beside(env, file) = file ? inputs(env, file.file_only) : inputs(env)

    def self.file(env, github, commit = env.fetch("GITHUB_SHA"))
      # Through the contents endpoint, as the changelog is read: nothing of
      # the caller's is checked out before the record step.
      text = github.file(SettingsFile::PATH, commit)
      SettingsFile.new(text, "at #{commit[0, 7]}").settings if text
    end

    def self.winget(env, github)
      # The release job of the same run stopped at a file that Cutter can't
      # use.
      file = file(env, github)
      (file.is_a?(FileSettings) ? file : FileOnlySettings.new).winget
    end

    def self.inputs(env, file_only = FileOnlySettings.new)
      # The settings only the file gives have no input, so a file that holds
      # none of the other settings still gives them.
      settings = InputSettings.new(env, file_only)
      settings.problem&.then { UnusableSettings.new(it) } || settings
    end
  end
end
