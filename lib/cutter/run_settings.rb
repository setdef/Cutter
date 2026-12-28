# frozen_string_literal: true

require_relative "file_settings"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  class RunSettings
    # The end of a release branch's name.
    LINE = %r{release/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z}

    def initialize(env, github)
      @env = env
      @github = github
    end

    def in(file)
      return file if file.is_a?(UnusableSettings)

      # A line cut from an old tag has the names of that day, or none, and no
      # run changes its settings file.
      LINE.match?(@env.fetch("GITHUB_REF_NAME")) ? renamed(file) : file
    end

    private

    def renamed(file)
      default = @env.fetch("CUTTER_DEFAULT_BRANCH")
      settings = default.empty? ? file : of(default)
      settings.is_a?(UnusableSettings) ? settings : file.named(settings.branches)
    end

    def of(branch)
      text = @github.file(SettingsFile::PATH, branch).to_s
      # No file gives no name, as a mapping with no key does.
      text.empty? ? FileSettings.new({}) : SettingsFile.new(text, "on #{branch}, the default branch").settings
    end
  end
end
