# frozen_string_literal: true

require "English"
require_relative "unknown_release"

module Cutter
  class ToldReleases
    def initialize(desk, step, account)
      @desk = desk
      @step = step
      @account = account
    end

    def read
      yield
    rescue UnknownRelease
      # The build cop reverts a commit for a job that fails, so an input that
      # Cutter can't read gets an issue.
      problem = $ERROR_INFO.to_s
      @step.warning(problem)
      @desk.settle([@account.unread.concern(problem)], [], 0)
    end

    def settle(releases, moot = [])
      told = releases.to_h { |release| [release.key, concern(release, yield(release, moot))] }
      done = told.reject { |_, concern| concern }.keys
      @desk.settle(told.values.compact, [@account.unread.key, *done, *(moot - told.keys)], 0)
    end

    private

    def concern(release, problems)
      return if problems.empty?

      problems.each { @step.warning("#{@account.failure(release)}: #{it}") }
      @account.concern(release, problems)
    end
  end
end
