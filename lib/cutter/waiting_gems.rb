# frozen_string_literal: true

require "English"
require_relative "github/error"

module Cutter
  class WaitingGems
    # The step of Cutter's rubygems job, in rubygems.yml, that runs only when
    # RubyGems.org's limit held files back.
    SIGN = "Leave what waits to the build cop"
    # For how long after a release the job leaves the sign.
    PATIENCE = 2 * 24 * 60 * 60
    # A day longer, so that a job that left the sign just before then still
    # runs again.
    DAYS = PATIENCE + (24 * 60 * 60)
    # A later try meets first the limit that RubyGems.org counts over an hour.
    SPACING = 60 * 60
    LATER = "a later run of the build cop looks again at the releases whose gems wait"

    def initialize(gems, jobs)
      @gems = gems
      @jobs = jobs
    end

    def publish(github, turns, step)
      # A run that goes on hides that its commit passed, so no job runs again
      # while the build cop looks for a commit that broke a branch.
      return if turns.any?(&:busy?)

      found = waiting(github)
      again(found, step) if found && !@jobs.going?
    rescue GitHub::Error
      step.warning("#{$ERROR_INFO}; #{LATER}")
    end

    private

    def again(found, step)
      tag, job = found
      @jobs.rerun(job)
      step.summarize("- RubyGems.org: Cutter ran the rubygems job of the run of #{tag} again, since " \
                     "RubyGems.org's limit held gems back.")
    end

    def waiting(github)
      released = @gems.since(@jobs.now - DAYS)
      one_per_commit(released, github).lazy.filter_map { due(it) }.first unless released.empty?
    end

    def one_per_commit(tags, github)
      # Releases of one commit share its run, so one of each stands for all.
      commits = github.tags
      tags.select { commits.key?(it) }.uniq { commits.fetch(it) }
    end

    def due(tag)
      job = @jobs.of(tag, "rubygems")
      [tag, job] if job&.passed?(SIGN) && rested?(job)
    end

    def rested?(job)
      now = @jobs.now
      job.due?(now - SPACING, now)
    end
  end
end
