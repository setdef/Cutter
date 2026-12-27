# frozen_string_literal: true

require "json"
require_relative "unknown_release"

module Cutter
  class ReleasesOutput
    UNREAD = "the releases input is no object of releases with tags, as the release workflow's releases output is"
    TAGGED = ->(release) { release.is_a?(Hash) && release[:tag].is_a?(String) }

    def self.parsed(text)
      JSON.parse(text, symbolize_names: true)
    rescue JSON::ParserError
      nil
    end

    def initialize(text)
      @releases = ReleasesOutput.parsed(text)
      raise UnknownRelease, UNREAD unless @releases.is_a?(Hash) && @releases.values.all?(&TAGGED)
    end

    def tags = prefixed.values

    def prefixed = @releases.to_h { |prefix, release| [prefix.to_s, release.fetch(:tag)] }
  end
end
