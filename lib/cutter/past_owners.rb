# frozen_string_literal: true

require_relative "version_owners"

module Cutter
  class PastOwners
    def initialize(checkout, news, target)
      @checkout = checkout
      @news = news
      @target = target
    end

    def judging(places)
      # git's history is read only for a version that may be Cutter's to
      # lower, so that a project without one waits for no fetch.
      release = @news.previous
      return if places.empty? || !release

      commit = @news.commit
      yield VersionOwners.new(@checkout.past(release, commit), commit, @target)
    end
  end
end
