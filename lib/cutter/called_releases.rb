# frozen_string_literal: true

require_relative "awaited_stable"
require_relative "hold"
require_relative "late_report"

module Cutter
  class CalledReleases
    def initialize(previews)
      # What a branch's newest commit calls for, of each project.
      @previews = previews
    end

    def late = LateReport.of(@previews)

    def hold(checkout) = @previews.filter_map { AwaitedStable.new(it).hold(checkout) }.first || nothing

    def to_a = @previews.select(&:releasable)

    private

    def nothing = (Hold.summary(@previews.map(&:idle).uniq.join("\n")) if to_a.empty?)
  end
end
