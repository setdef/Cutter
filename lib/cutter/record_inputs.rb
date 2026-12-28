# frozen_string_literal: true

require_relative "caller_command"
require_relative "caller_repository"
require_relative "caller_workflow"
require_relative "checkouts"
require_relative "recorded_release"
require_relative "release_to_record"
require_relative "settings"
require_relative "step_env"

module Cutter
  class RecordInputs
    def initialize(env, log, date)
      @env = env
      @log = log
      @date = date
    end

    def tag = RecordedRelease.new(@env).name

    def workflow = CallerWorkflow.file(@env)

    def checkouts(folder, credentials)
      Checkouts.new(url: "#{CallerRepository.url(@env)}.git", folder:, credentials:, log: @log)
    end

    def commands = ->(text) { CallerCommand.new(text, @log) }

    def release(github)
      settings = Settings.read(@env, github)
      case settings
      when UnusableSettings then settings
      else ReleaseToRecord.new(StepEnv.new(@env, settings), @log, @date)
      end
    end
  end
end
