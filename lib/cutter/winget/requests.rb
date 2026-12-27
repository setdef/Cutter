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

      def waiting(branch, version) = find(branch)&.then { it if it.adds?(version) && !it.failed? }

      def past(branch)
        find(branch)&.then { Past.new(it.version || NONE, @fork.texts(it, branch)) }
      end

      def drop(branch, version)
        find(branch)&.then { @community.close(it) if it.adds?(version) }
      end

      def put(branch, files, words)
        @fork.offer(branch, files, words.fetch(:title))
        open = find(branch)
        # What Microsoft said of the files before no longer holds.
        open ? @community.amend(open, words).renewed : @community.open(@fork.account, branch, words)
      end
    end
  end
end
