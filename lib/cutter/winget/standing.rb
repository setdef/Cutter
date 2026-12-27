# frozen_string_literal: true

require_relative "../version"
require_relative "past"

module Cutter
  module WinGet
    class Standing
      # Lower than any version that a release has.
      NONE = Version.new(0, 0, 0).freeze

      def initialize(identifier, community, fork)
        @identifier = identifier
        @community = community
        @fork = fork
        @published = community.versions(identifier)
        @newest = [*@published, request(main)&.version].compact.max || NONE
      end

      def request(branch) = @community.request(@fork.account, branch)

      def published?(version) = @published.include?(version)

      def superseded?(version) = newer?(version) && !patch?(version)

      def branch(version)
        # A patch of an older line never takes the place of a newer version,
        # and the next release never takes the patch's.
        newer?(version) ? "#{main}-#{version}" : main
      end

      def past
        # The words of a request that reviewers have read count before those
        # of the last version that WinGet has.
        awaited || last
      end

      private

      def main = "cutter/#{@identifier}"

      def awaited
        open = request(main)
        Past.new(open.version || NONE, @fork.texts(open, main)) if open
      end

      def last = @published.max&.then { Past.new(it, @community.manifests(@identifier, it)) }

      def newer?(version) = version < @newest

      def patch?(version) = !version.release_branch.nil? && version.line < @newest.line
    end
  end
end
