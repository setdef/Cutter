# frozen_string_literal: true

require_relative "hold"
require_relative "version"

module Cutter
  class LaterTag
    def initialize(news, tagged)
      @news = news
      @tagged = tagged
    end

    def problem(github) = later || other(github)

    private

    def later
      found = @news.history.later
      return unless found

      Hold.notice("#{found.tag} is on #{found.commit[0, 7]}, which comes after #{short}, so Cutter doesn't release " \
                  "#{@tagged.tag} from #{short}: no release comes after a newer one")
    end

    def other(github)
      # A tag GitHub published is the commit's release, which the run names
      # as its own, so only a tag with no release yet waits for its run. The
      # run may release a tag of the version it calls for itself, except
      # 1.0.0, which only the run for a person's tag releases.
      name = @tagged.tag.to_s
      found = @news.history.on_commit.find { (it.first_stable? || it.tag.to_s != name) && !it.published?(github) }
      Hold.notice(taken(found.tag)) if found
    end

    def taken(tag)
      "#{tag} points at #{short} already, so the run for that tag releases it, #{otherwise(tag)}"
    end

    def otherwise(tag)
      # No later commit is released until 1.0.0 is published. A tag of any
      # other version uses its version up once it is pushed, so when its run
      # stops, the commit's changes go out with a later commit's release.
      stable = tag.version == Version::STABLE
      return "and until GitHub publishes that release, Cutter releases no later commit" if stable

      "unless that run stops, and then a later commit's run releases #{short}'s changes"
    end

    def short = @news.commit[0, 7].to_s
  end
end
