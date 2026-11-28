# frozen_string_literal: true

require_relative "version"

module Cutter
  class CalledVersion
    def initialize(tag, news)
      @tag = tag
      @news = news
    end

    def problem
      version = @tag.version
      "#{@news} calls for #{called}, not #{version}" unless allowed.include?(version)
    end

    private

    def called = @news.changes.version_after(@news.previous_version)

    def allowed
      # Cutter never picks 1.0.0, so it takes the tag of a person who does,
      # after a 0.X.Y release.
      @news.previous_version&.stable? == false ? [called, Version::STABLE] : [called]
    end
  end
end
