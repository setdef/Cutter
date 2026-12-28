# frozen_string_literal: true

require_relative "dated_news"
require_relative "hold"
require_relative "passed_jobs"
require_relative "planned_release"
require_relative "run_artifact"
require_relative "series"
require_relative "tagged"

module Cutter
  class ReleaseRun
    class Faulty < StandardError; end

    def initialize(env, github, report)
      @env = env
      @github = github
      @report = report
      @released = []
    end

    # @dynamic released
    attr_reader :released

    def of(story)
      planned = plans(story)
      telling(planned) { make(story, planned) }
    end

    private

    def telling(planned)
      yield
    ensure
      # What went out before a failure is out all the same.
      @released = planned.select(&:published?)
      @report.published(@released.map(&:tagged))
    end

    def plans(story)
      artifact = RunArtifact.new(@env, @github)
      story.names.map { plan(it, story.commit, artifact) }
    end

    def plan(name, commit, artifact)
      project = @env.settings.packages.of_tag(name)
      news = DatedNews.new(@github, project, Tagged.new(project.tag(name), commit))
      PlannedRelease.new(@github, news, artifact.of(project))
    end

    def make(story, planned)
      hold = story.hold(planned) || unpassed(story.names) || faulty(planned)
      hold ? @report.held(hold) : planned.reject(&:published?).each { release(it) }
    end

    def unpassed(names)
      problem = PassedJobs.new(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")), Series.new(names)).problem
      Hold.summary(problem) if problem
    end

    def faulty(planned)
      # The job fails, so that the build cop runs it again, and takes Cutter's
      # commit back if that doesn't help.
      problem = planned.lazy.filter_map(&:problem).first
      raise Faulty, problem if problem
    end

    def release(plan)
      tag = plan.tag
      refusal = plan.make(@env.fetch("GITHUB_REPOSITORY").split("/").last.to_s, @report.log)
      refusal ? @report.left(tag, refusal) : @report.out(tag)
    end
  end
end
