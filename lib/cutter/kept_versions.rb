# frozen_string_literal: true

require_relative "higher_versions"

module Cutter
  class KeptVersions
    def initialize(news, target, own, written)
      @news = news
      @target = target
      @own = own
      @written = written
    end

    def before = @news.previous&.version

    def include?(version) = versions.any?(version)

    def tries
      # With no file of its own to state it, a project whose version Cutter
      # wrote before a run released it, or a person raised, shows that version
      # in the places its entries cover alone.
      lone? ? [self, HigherVersions.new(before)] : [self]
    end

    private

    def lone? = @own.none?(&:reading) && (before || !@target)

    def stated
      # The places are all that shows what Cutter wrote into a project with no
      # file of its own, and a revert may have put the release before back
      # into some of them.
      lone? ? @written.to_a : @own.map(&:reading)
    end

    def versions
      # Asked for only once a place is found, since the release before costs a
      # run requests.
      @versions ||= [before, @target, *stated].compact
    end
  end
end
