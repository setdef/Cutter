# frozen_string_literal: true

module Cutter
  module BuildCop
    TakeBackCause = Data.define(:run, :why, :note, :stops)

    class TakeBackCause
      # @dynamic run, why, note, stops

      # Cutter takes nobody else's commit back beneath its own.
      FIRST = "Cutter's commit goes before any other."

      def self.failed(failure) = red(failure, "#{failure.red_jobs.again}. #{FIRST}")

      def self.blamed(failure, blame) = red(failure, "#{failure.red_jobs.again}, and #{blame}. #{FIRST}")

      def self.spent(failure) = red(failure, "The build cop runs its failed jobs no more.").with(stops: true)

      def self.ended(run)
        green("#{run} made it, and ended without its release.", "#{run.url} ended without its release.\n")
      end

      def self.gone(commit) = green("GitHub has no run at #{commit.maker} any more.", "")

      def self.red(failure, why)
        run = failure.run
        jobs = failure.red_jobs
        new(run.id.to_s, "#{run} #{jobs.outcome}. #{why}", jobs.listed(run.url), false)
      end

      def self.green(why, note) = new("", why, note, false)

      private_class_method :red, :green
    end
  end
end
