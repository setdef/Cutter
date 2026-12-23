# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "latest_release"

module Cutter
  class EarlierRelease
    def initialize(github, previews)
      @github = github
      @previews = previews
    end

    def finish(step)
      # A release published before this run whose record or move of stable
      # didn't finish is finished in this run's record step, so that no
      # person has to.
      left = found(step)
      left ? left.report(step) : step.output(published: false, record: false)
    end

    private

    def found(step)
      # Each project's preview holds its news, the same for what is
      # unfinished, so that neither asks GitHub what the other has.
      @previews.lazy.filter_map { LatestRelease.new(@github, it.project, it.news).unfinished }.first
    rescue GitHub::Error
      # What held this run's release is still the desk's to tell.
      message = "#{$ERROR_INFO}; a later run finishes an earlier release that is unfinished"
      step.note(message, message)
      nil
    end
  end
end
