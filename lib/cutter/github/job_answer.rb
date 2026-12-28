# frozen_string_literal: true

require "time"
require_relative "../build_cop/attempt"
require_relative "../build_cop/passed_job"
require_relative "../build_cop/red_job"
require_relative "../job"

module Cutter
  module GitHub
    class JobAnswer
      # The step of Cutter's release job that says GitHub failed it, in
      # release.yml.
      LEFT = "Leave the rest to the build cop"

      def initialize(json)
        @json = json
        @conclusion = json["conclusion"]
      end

      def red? = !Job::GREEN.include?(@conclusion)

      def passed? = job.passed?

      def skipped? = !red? && !passed?

      def name = @json.fetch("name")

      def job = Job.new(id, name, @conclusion)

      def red_job = BuildCop::RedJob.new(name, ending, time("completed_at"), time("started_at"), id:)

      def passed_job = BuildCop::PassedJob.new(name, time("started_at"), id:)

      private

      def id = @json.fetch("id")

      def left? = @json["steps"].to_a.any? { it["name"] == LEFT && it["conclusion"] == "failure" }

      def time(field) = @json[field]&.then { Time.iso8601(it) }

      def ending
        return :stranded if left?
        return :failed if BuildCop::Attempt::FAILED.include?(@conclusion)

        # GitHub cancels a job that no runner took, which has no steps and no
        # runner's name. It also cancels the rest of a matrix once one of its
        # jobs fails, and a job that ran past its time limit.
        @json.fetch("steps").any? || !@json["runner_name"].to_s.empty? ? :canceled : :stranded
      end
    end
  end
end
