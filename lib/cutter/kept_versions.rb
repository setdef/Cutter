# frozen_string_literal: true

require_relative "higher_versions"

module Cutter
  class KeptVersions
    def initialize(news, target, own)
      @news = news
      @target = target.version
      @own = own
      @also = target.also
    end

    def before = @news.previous&.version

    def include?(version) = versions.any?(version) || @also.include?(version)

    def tries
      # With no file of its own to state it, a project whose version Cutter
      # wrote before a run released it, or a person raised, shows that version
      # in the places its entries cover alone.
      lone? ? [self, HigherVersions.new(before)] : [self]
    end

    private

    def lone? = @own.none?(&:reading) && (before || !@target)

    def versions
      # Asked for only once a place is found, since the release before costs a
      # run requests.
      @versions ||= [before, @target, *@own.map(&:reading)].compact
    end
  end
end
