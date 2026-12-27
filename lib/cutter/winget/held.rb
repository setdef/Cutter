# frozen_string_literal: true

require_relative "../unproposed_releases"
require_relative "waiting"

module Cutter
  module WinGet
    class Held < Waiting
      def initialize(tag, problems)
        super(problems)
        @tag = tag
      end

      def concerns = [UnproposedReleases.answered(@tag, said)]
    end
  end
end
