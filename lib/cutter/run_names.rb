# frozen_string_literal: true

require_relative "file_settings"
require_relative "settings_file"
require_relative "unusable_settings"

module Cutter
  class RunNames
    # The end of a release line's branch, and of the tag of a patch from
    # 1.0.0 on, which is released from one.
    LINE = %r{release/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z}
    PATCH = /(?<![\d.])[1-9]\d*\.\d+\.[1-9]\d*\z/

    def initialize(env, github)
      @env = env
      @github = github
    end

    def in(file)
      return file if file.is_a?(UnusableSettings)

      # A line cut from an old tag has the names of that day, or none, and no
      # run changes its settings file.
      given = file || FileSettings.new({})
      line?(given) ? renamed(given) : file
    end

    private

    def line?(file)
      name = @env.fetch("GITHUB_REF_NAME")
      return LINE.match?(name) unless @env.fetch("GITHUB_REF_TYPE") == "tag"

      # A patch may be on the mainline branch instead, whose files have the
      # names already.
      PATCH.match?(name) && !@github.on_branch?(@env.fetch("GITHUB_SHA"), file.branches.trunk)
    end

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
