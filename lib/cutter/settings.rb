# frozen_string_literal: true

require_relative "backports"
require_relative "input_settings"
require_relative "settings_file"
require_relative "undeclared_files"
require_relative "unusable_settings"

module Cutter
  module Settings
    def self.read(env, github) = from(env, file(env, github))

    def self.from(env, file)
      case file
      when UnusableSettings then file
      # A file with none of the release and version workflows' settings says
      # nothing of them, so their inputs stand, as with no file.
      else (file if file&.release?) || beside(env, file)
      end
    end

    def self.beside(env, file) = file ? inputs(env, file.backports, file.version_files) : inputs(env)

    def self.file(env, github)
      # The commit the run is for, through the contents endpoint, as the
      # changelog is read: nothing of the caller's is checked out before the
      # record step.
      commit = env.fetch("GITHUB_SHA")
      text = github.file(SettingsFile::PATH, commit)
      SettingsFile.new(text, commit).settings if text
    end

    def self.inputs(env, backports = Backports::DEFAULT, version_files = UndeclaredFiles.new)
      # The backport policy and the version files have no input, so a file
      # that holds none of the other settings still gives them.
      settings = InputSettings.new(env, backports, version_files)
      settings.problem&.then { UnusableSettings.new(it) } || settings
    end
  end
end
