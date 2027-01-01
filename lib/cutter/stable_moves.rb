# frozen_string_literal: true

require_relative "github/error"
require_relative "highest_stable"
require_relative "stable_move"

module Cutter
  class StableMoves
    def initialize(env, github, report)
      @env = env
      @github = github
      @report = report
    end

    def after(released, tag_source)
      released.map(&:stable).each { move(it, @report.of_stable(it.name)) }
      # A release from 1.0.0 on has had its move just now.
      lagging(tag_source) if for_trunk? && released.none? { it.tag.moves_stable? }
    end

    private

    def move(stable, report) = StableMove.new(stable, @github, report).run

    def for_trunk? = @env.fetch("GITHUB_REF_NAME") == branches.trunk

    def branches = @env.settings.branches

    def lagging(tag_source)
      @env.settings.packages.followed_by_stable.each { catch_up(it, tag_source) }
    end

    def catch_up(project, tag_source)
      stable = HighestStable.of(@github, tag_source, project)
      move(stable, @report.of_lagging(stable.name)) if stable
    rescue GitHub::Error
      @report.unlooked(branches.stable, GitHub::Error.caught)
    end
  end
end
