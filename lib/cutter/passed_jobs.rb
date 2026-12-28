# frozen_string_literal: true

require_relative "job"
require_relative "series"

module Cutter
  class PassedJobs
    def self.of(env, github, names = [])
      new(github, Integer(env.fetch("CUTTER_CHECK_RUN_ID")), Series.new(names))
    end

    def initialize(github, own_job_id, tag, conclusions = Job::PASSED)
      @github = github
      @own_job_id = own_job_id
      @tag = tag
      @conclusions = conclusions
    end

    def problem
      names = unpassed.map(&:name)
      "#{Series.new(names)} did not pass in this run, so #{@tag} is not released" unless names.empty?
    end

    private

    def unpassed
      # GitHub lists the job that checks among the run's jobs, still in
      # progress. Its check run's id tells it apart from every other job, even
      # one with the same name.
      @github.jobs.reject { |job| job.id == @own_job_id || job.ended?(@conclusions) }
    end
  end
end
