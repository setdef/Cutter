# frozen_string_literal: true

require_relative "issues/standing_concern"
require_relative "late_doubt"
require_relative "release_concerns"

module Cutter
  class LateReport
    TRIED = "Cutter looked for a commit since the newest release that added the entry together with a change to more " \
            "than documentation, and would then have released the entry in the next version. It found none, so it " \
            "can't tell a change that waits for a release from a note that someone added to the section on purpose."
    TODO = "If the entry states a change that no release has, move it to `## [Unreleased]`, and the next release " \
           "lists it. That happens when git rebases or merges a commit over the commit that dated the section. If " \
           "you meant to add it to the section, leave it there, and close this issue after the project's next " \
           "release: until then, each run files another while the entry is there. [An entry added under a dated " \
           "section](#{ReleaseConcerns::REFERENCE.sub('reference/release', 'explanation/versions')}" \
           "#an-entry-added-under-a-dated-section) has the details. Close this issue yourself once you have done " \
           "either.".freeze

    def self.of(previews) = new(previews.flat_map { LateDoubt.of(it) })

    def initialize(doubts)
      @doubts = doubts
    end

    def tell(step) = @doubts.map(&:to_s).each { step.note("#{it}.", it) }

    def concerns = @doubts.group_by(&:section).map { |section, doubts| LateReport.concern(section, doubts) }

    def self.concern(section, doubts)
      Issues::StandingConcern.new(key: "dated #{section}", title: "No release lists an entry under #{section}",
                                  happened: doubts.map(&:to_s), tried: TRIED, todo: TODO)
    end
  end
end
