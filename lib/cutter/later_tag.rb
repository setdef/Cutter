# frozen_string_literal: true

require_relative "hold"

module Cutter
  class LaterTag
    def initialize(news, tagged)
      @news = news
      @tagged = tagged
    end

    def problem(github) = later || other(github)

    private

    def later
      found = @news.later
      return unless found

      Hold.notice("#{found.tag} is on #{found.commit[0, 7]}, which comes after #{short}, so Cutter releases nothing " \
                  "from #{short}: no release comes after a newer one")
    end

    def other(github)
      name = @tagged.tag.to_s
      found = @news.on_commit.find { it.tag.to_s != name }
      Hold.notice(taken(found, github)) if found
    end

    def taken(found, github)
      said = "#{found.tag} points at #{short} already, so the run for that tag releases it"
      return said if found.published?(github)

      # A tag's version is used up once it is pushed, so when the run for a
      # tag that GitHub has no release of stops, the commit's changes go out
      # with a later commit's release.
      "#{said}, unless that run stops, and then a later commit's run releases #{short}'s changes"
    end

    def short = @tagged.commit[0, 7].to_s
  end
end
