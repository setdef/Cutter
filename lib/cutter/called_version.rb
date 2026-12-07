# frozen_string_literal: true

require_relative "version"

module Cutter
  class CalledVersion
    def initialize(tag, news)
      @tag = tag
      @news = news
    end

    def problem
      @tag.uncalled(@news, called) unless allowed.include?(@tag.version)
    end

    private

    def called = @news.changes.version_after(@news.previous&.version)

    def allowed
      # Cutter never picks 1.0.0, so it takes the tag of a person who does,
      # after a 0.X.Y release.
      @news.previous&.version&.stable? == false ? [called, Version::STABLE] : [called]
    end
  end
end
