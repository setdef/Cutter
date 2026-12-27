# frozen_string_literal: true

module Cutter
  module WinGet
    class Place
      def initialize(version, newest)
        @version = version
        @newest = newest
      end

      def behind? = @version < @newest

      def superseded? = behind? && !patch?

      private

      def patch? = @version.release_branch ? @version.line < @newest.line : false
    end
  end
end
