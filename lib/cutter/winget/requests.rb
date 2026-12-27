# frozen_string_literal: true

require_relative "../version"
require_relative "community"
require_relative "fork"
require_relative "past"

module Cutter
  module WinGet
    class Requests
      # Lower than any version that a release has.
      NONE = Version.new(0, 0, 0).freeze

      def initialize(community, fork)
        @community = community
        @fork = fork
      end

      def find(branch) = @community.request(@fork.account, branch)

      def past(branch)
        # The words of a request that reviewers have read count before those
        # of the last version that WinGet has.
        find(branch)&.then { Past.new(it.version || NONE, @fork.texts(it, branch)) }
      end

      def put(branch, files, words)
        @fork.offer(branch, files, words.fetch(:title))
        open = find(branch)
        open ? @community.amend(open, words) : @community.open(@fork.account, branch, words)
      end
    end
  end
end
