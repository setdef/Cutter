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

      def find(branch) = @community.request(@fork.head(branch))

      def waiting(branch, version) = find(branch)&.then { it if it.adds?(version) && !it.failed? }

      def past(branch)
        # A request that Microsoft closed without taking its version still has
        # what a reviewer changed in it.
        last = @community.history(@fork.head(branch)).first
        words(@community.read(last), branch) if last && !last.fate.merged?
      end

      def drop(branch, version)
        find(branch)&.then { @community.close(it) if it.adds?(version) }
      end

      def put(branch, files, words)
        @fork.offer(branch, files, words.fetch(:title))
        open = find(branch)
        # What Microsoft said of the files before no longer holds.
        open ? @community.amend(open, words).renewed : @community.open(@fork.head(branch), words)
      end

      private

      def words(request, branch) = Past.new(request.version || NONE, @fork.texts(request, branch)).whole
    end
  end
end
