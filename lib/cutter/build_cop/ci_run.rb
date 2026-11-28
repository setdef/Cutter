# frozen_string_literal: true

module Cutter
  module BuildCop
    class CIRun
      # @dynamic id, commit, url
      attr_reader :id, :commit, :url

      def initialize(id:, commit:, attempt:, url:)
        @id = id
        @commit = commit
        @attempt = attempt
        @url = url
      end

      def passed? = @attempt.passed?

      def failed? = @attempt.failed?

      def counted? = @attempt.counted?

      def rerun? = @attempt.again?

      def to_s = "CI run [#{@id}](#{@url})"
    end
  end
end
