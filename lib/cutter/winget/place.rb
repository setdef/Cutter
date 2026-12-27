# frozen_string_literal: true

module Cutter
  module WinGet
    class Place
      def initialize(version, newest)
        @version = version
        @newest = newest
      end

      def branch(identifier)
        # A patch of an older line never takes the place of a newer version,
        # and the next release never takes the patch's.
        [identifier.branch, *(@version if behind?)].join("-")
      end

      def superseded? = behind? && !patch?

      private

      def behind? = @version < @newest

      def patch? = @version.release_branch ? @version.line < @newest.line : false
    end
  end
end
