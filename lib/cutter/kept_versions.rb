# frozen_string_literal: true

module Cutter
  class KeptVersions
    def initialize(news, target, own)
      @news = news
      @target = target
      @own = own
    end

    def include?(version) = versions.any?(version)

    private

    def versions
      # Asked for only once a place is found, since the release before costs a
      # run requests.
      @versions ||= [@news.previous&.version, @target, *@own.readings].compact
    end
  end
end
