# frozen_string_literal: true

require "English"
require_relative "build_version"
require_relative "github/error"
require_relative "settings"
require_relative "step"
require_relative "step_env"
require_relative "trigger"
require_relative "unusable_settings"
require_relative "version_names"
require_relative "version_record"

module Cutter
  class VersionCommand
    # A missing token's problem names the release step, which this isn't.
    TOKENLESS = "the version step got no GitHub token on standard input"

    def initialize(env, out)
      @env = env
      @step = Step.new(env, out)
    end

    def run(github)
      Trigger.new(@env).admit(passed: method(:pass), stopped: method(:stop)) do
        github.problem ? unread(TOKENLESS) : named(Settings.read(@env, github), github)
      end
    rescue GitHub::Error
      unread($ERROR_INFO.to_s)
    end

    private

    # @dynamic env, step
    attr_reader :env, :step

    def commit = @env.fetch("GITHUB_SHA")

    def named(settings, github)
      case settings
      when UnusableSettings then stop(settings.problem)
      else write(StepEnv.new(@env, settings), github)
      end
    end

    def write(env, github)
      VersionRecord.from(env).write(VersionNames.new(env, @step).tags(github))
      0
    end

    def unread(why)
      # Without the settings, the record holds none, so that the release job
      # says the build was told no version, not that the settings differ.
      VersionRecord.unread(@env).write(build.lost(why))
      0
    end

    def pass(message)
      @step.notice(message)
      build.unnamed([])
      0
    end

    def build = BuildVersion.new(@step, commit)

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end
  end
end
