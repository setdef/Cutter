# frozen_string_literal: true

require "time"
require_relative "../build_cop/passed_job"
require_relative "../build_cop/red_job"
require_relative "../job"
require_relative "job_ending"

module Cutter
  module GitHub
    class JobAnswer
      def initialize(json)
        @json = json
        @conclusion = json["conclusion"]
      end

      def red? = !Job::GREEN.include?(@conclusion)

      def passed? = job.passed?

      def skipped? = !red? && !passed?

      def name = @json.fetch("name")

      def job = Job.new(id, name, @conclusion)

      def red_job = BuildCop::RedJob.new(name, JobEnding.new(@json).kind, time("completed_at"), time("started_at"), id:)

      def passed_job = BuildCop::PassedJob.new(name, time("started_at"), id:)

      private

      def id = @json.fetch("id")

      def time(field) = @json[field]&.then { Time.iso8601(it) }
    end
  end
end
