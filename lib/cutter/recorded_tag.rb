# frozen_string_literal: true

require_relative "changelog_file"
require_relative "stable_branch"
require_relative "tag_check"

module Cutter
  class RecordedTag < TagCheck
    def self.of(github, tagged, project)
      tag = tagged.tag
      trunk = ChangelogFile.new(github, project.changelog, tag.branches.trunk)
      new(github, tag, trunk, StableBranch.new(github, tagged, project))
    end

    def initialize(github, tag, trunk, stable)
      super(github, tag)
      @trunk = trunk
      @stable = stable
      @answers = {}
    end

    def finished? = @answers.fetch(:finished) { @answers[:finished] = recorded? && !@stable.lags? }

    def published? = @answers.fetch(:published) { @answers[:published] = github.release?(tag.to_s) }

    def unread? = @trunk.problem ? true : false

    def done = "GitHub has a release #{tag} already, and its record is finished, so this run has nothing left to do"

    def unfinished
      branches = tag.branches
      changelog = "#{branches.trunk}'s changelog"
      return "#{changelog} records it, but #{lagging(branches.stable)}" if recorded?

      "#{changelog} has no ## [#{tag.version}] heading yet, so Cutter records the release"
    end

    private

    def lagging(stable) = "#{stable} doesn't point at it, so Cutter moves #{stable}"

    def recorded?
      # A pre-release has no record: its entries stay under Unreleased for
      # the release of its major version.
      tag.prerelease? || @trunk.released?(tag.version)
    end
  end
end
