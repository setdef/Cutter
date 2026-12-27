# frozen_string_literal: true

require_relative "gem_release"
require_relative "releases_output"
require_relative "unpushed_gems"

module Cutter
  class RubyGemsStep
    def initialize(releases, step, desk)
      @releases = ReleasesOutput.new(releases).tags.map { GemRelease.of(it, step) }
      @step = step
      @desk = desk
    end

    def run(files, registry)
      told = @releases.to_h { |release| [release.key, concern(release, release.push(files, registry))] }
      @desk.settle(told.values.compact, told.reject { |_, concern| concern }.keys, 0)
    end

    private

    def concern(release, problems)
      return if problems.empty?

      problems.each { @step.warning("Cutter can't push #{release} to RubyGems.org: #{it}") }
      UnpushedGems.concern(release, problems)
    end
  end
end
