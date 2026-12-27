# frozen_string_literal: true

module Cutter
  class ToldReleases
    def initialize(desk, step, account)
      @desk = desk
      @step = step
      @account = account
    end

    def settle(releases, cleared = [])
      told = releases.to_h { |release| [release.key, concern(release, yield(release))] }
      @desk.settle(told.values.compact, cleared + told.reject { |_, concern| concern }.keys, 0)
    end

    private

    def concern(release, problems)
      return if problems.empty?

      problems.each { @step.warning("#{@account.failure(release)}: #{it}") }
      @account.concern(release, problems)
    end
  end
end
