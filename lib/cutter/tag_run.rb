# frozen_string_literal: true

require "English"
require_relative "deprecations"
require_relative "github/error"
require_relative "release_inputs"
require_relative "settings"
require_relative "step_env"
require_relative "tag_delivery"
require_relative "tag_stop"
require_relative "tagged_left"
require_relative "unusable_settings"

module Cutter
  class TagRun
    def initialize(env, step, desk, err)
      @env = env
      @step = step
      @desk = desk
      @err = err
    end

    def release(github, checkouts)
      settings = Settings.read(@env, github)
      case settings
      when UnusableSettings then stop.refused(settings.problem)
      else settle(settings, github, checkouts)
      end
    rescue GitHub::Error
      stop.waiting($ERROR_INFO)
    end

    private

    def settle(settings, github, checkouts)
      Deprecations.new(settings).announce(@step)
      env = StepEnv.new(@env, settings)
      judge(ReleaseInputs.of_tag(env, github), github) do |candidate|
        TaggedLeft.new(github, settings.packages.of_tag(tag), candidate).tell(@step, checkouts)
      end
    end

    def judge(candidate, github, &)
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return stop.held(problem) if problem

      TagDelivery.new(@step, @desk, @err).of(candidate, github, &)
    end

    def stop = TagStop.new(tag, @step, @desk)

    def tag = @env.fetch("GITHUB_REF_NAME")
  end
end
