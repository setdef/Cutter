# frozen_string_literal: true

require_relative "finding"
require_relative "job_lint"
require_relative "workflow_jobs"
require_relative "yaml_places"

module Cutter
  module CommandLine
    class WorkflowLint
      def initialize(file)
        @file = file
        @jobs = WorkflowJobs.new(file.jobs)
      end

      def name = @file.name

      def ours? = @jobs.of("prepare") ? true : false

      def findings
        prepare = @jobs.of("prepare") or return []

        judged.flat_map { JobLint.new(it, @jobs, prepare.id).problems }.map { |place, message| finding(place, message) }
      end

      def pins = @jobs.flat_map(&:calls).select(&:pin)

      def unlike(pin)
        # Two releases of Cutter in one project needn't fit each other.
        pins.reject { it.pin == pin }.map do |call|
          finding([*call.place, "uses"],
                  "pins Cutter at #{call.pin}, where your other jobs pin #{pin}: give all of them one release")
        end
      end

      private

      def judged
        # A job after the release checks out what was released, or nothing.
        last = @jobs.of("release")&.id
        @jobs.reject { it.kind || @jobs.before(it).include?(last) }
      end

      def finding(place, message) = Finding.new(name, message, YamlPlaces.new(@file.text).at(place))
    end
  end
end
