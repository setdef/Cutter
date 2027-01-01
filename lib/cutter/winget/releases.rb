# frozen_string_literal: true

require_relative "release"

module Cutter
  module WinGet
    class Releases
      def initialize(listed)
        @listed = listed
      end

      def of(prefix) = @listed.published.filter_map { Release.read(it, prefix) }.sort_by(&:version).reverse

      def newest(prefix) = of(prefix).first
    end
  end
end
