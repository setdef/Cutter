# frozen_string_literal: true

require_relative "file_settings"
require_relative "run_settings"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  module Settings
    def self.read(env, github) = RunSettings.new(env, github).in(file(env, github))

    def self.file(env, github, commit = env.fetch("GITHUB_SHA"))
      # Through the contents endpoint, as the changelog is read: nothing of
      # the caller's is checked out for it. No file gives no setting, as an
      # empty mapping does.
      text = github.file(SettingsFile::PATH, commit)
      text ? SettingsFile.new(text, "at #{commit[0, 7]}").settings : FileSettings.new({})
    end

    def self.winget(env, github)
      # The prepare job of the same run stopped at a file that Cutter can't
      # use.
      file = file(env, github)
      (file.is_a?(FileSettings) ? file : FileSettings.new({})).winget
    end
  end
end
