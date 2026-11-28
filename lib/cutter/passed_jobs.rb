# frozen_string_literal: true

require_relative "series"

module Cutter
  class PassedJobs
    def initialize(github, own_job_id, tag)
      @github = github
      @own_job_id = own_job_id
      @tag = tag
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
      @github.jobs.reject { |job| job.id == @own_job_id || job.passed? }
    end
  end
end
