# frozen_string_literal: true

require_relative "gem_release"
require_relative "issues/concern"
require_relative "releases_output"

module Cutter
  class RubyGemsStep
    REFERENCE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/rubygems.md"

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
      Issues::Concern.new(
        key: release.key, title: "Cutter can't push `#{release}` to RubyGems.org", happened: problems,
        tried: "Cutter tried to push each gem of the release #{release} that GitHub published to RubyGems.org, " \
               "with trusted publishing, as [the RubyGems.org workflow](#{REFERENCE}) says.",
        todo: "Put right what the lines under What happened say, then run the `rubygems` job of the run named " \
              "below again. RubyGems.org keeps each version it has, so a run again pushes only what it lacks. " \
              "Cutter closes this issue once a run pushes every gem of #{release}."
      )
    end
  end
end
