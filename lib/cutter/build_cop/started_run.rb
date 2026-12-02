# frozen_string_literal: true

require_relative "trial"

module Cutter
  module BuildCop
    class StartedRun
      # @dynamic id, branch
      attr_reader :id, :branch

      def initialize(id:, branch:, url:)
        @id = id
        @branch = branch
        @url = url
      end

      def watched?(guarded) = guarded.include?(@branch) || @branch.start_with?(Trial::PREFIX)

      def to_s = "run [#{@id}](#{@url})"
    end
  end
end
