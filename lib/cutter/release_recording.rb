# frozen_string_literal: true

module Cutter
  class ReleaseRecording
    def initialize(release, report, github)
      @release = release
      @report = report
      @github = github
    end

    def take(checkouts, commands)
      problem = @release.problem(@github)
      return @report.left(problem) if problem

      record_each(@release.recordings(@github, checkouts, commands), @release.stable(@github))
    end

    private

    def record_each(recordings, stable)
      first, *rest = recordings
      return moved(stable) unless first

      # A record that stops stops the rest, since trunk's heading is what
      # tells a later run the release is recorded. A workflow that doesn't start
      # stops nothing: the record commit is on its branch already.
      problem = first.problem
      return @report.stopped(first, problem) if problem

      [@report.finish(first, @github, @release.per_push(@github)), record_each(rest, stable)].max.to_i
    end

    def moved(stable)
      # The release is recorded on every branch, and the move comes after.
      @report.recorded(stable, @github)
    end
  end
end
