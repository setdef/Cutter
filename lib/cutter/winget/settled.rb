# frozen_string_literal: true

require_relative "../unproposed_releases"
require_relative "waiting"

module Cutter
  module WinGet
    class Settled < Waiting
      def initialize(tag)
        super()
        @tag = tag
      end

      def cleared = [UnproposedReleases.key(@tag)]
    end
  end
end
