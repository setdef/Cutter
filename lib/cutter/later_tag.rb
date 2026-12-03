# frozen_string_literal: true

require_relative "hold"

module Cutter
  class LaterTag
    def initialize(news, tagged)
      @news = news
      @tagged = tagged
    end

    def problem = later || other

    private

    def later
      found = @news.later
      return unless found

      Hold.notice("#{found.tag} is on #{found.commit[0, 7]}, which comes after #{short}, so Cutter releases nothing " \
                  "from #{short}: no release comes after a newer one")
    end

    def other
      name = @tagged.tag.to_s
      found = @news.on_commit.find { it.tag.to_s != name }
      Hold.notice("#{found.tag} points at #{short} already, so the run for that tag releases it") if found
    end

    def short = @tagged.commit[0, 7].to_s
  end
end
