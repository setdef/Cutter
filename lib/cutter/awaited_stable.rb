# frozen_string_literal: true

require_relative "changelog"
require_relative "hold"
require_relative "version"

module Cutter
  class AwaitedStable
    def initialize(preview)
      @project = preview.project
      @news = preview.news
    end

    def hold(checkout)
      # Only a person releases 1.0.0: they write its number and its heading in
      # one commit, and push its tag together with it.
      return if started? || !written?(checkout)

      Hold.summary("1.0.0 waits for you to push the tag #{@project.tag_of(Version::STABLE)}. Until then, Cutter " \
                   "releases nothing else.")
    end

    private

    def started? = @news.previous&.version&.stable? || @news.history.tagged(["1.0.0"]).any?

    def written?(checkout)
      Changelog.new(checkout.read(@project.changelog).to_s.scrub).released?(Version::STABLE)
    end
  end
end
