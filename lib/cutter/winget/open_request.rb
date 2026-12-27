# frozen_string_literal: true

require_relative "again"
require_relative "failures"
require_relative "held"
require_relative "waiting"

module Cutter
  module WinGet
    class OpenRequest
      def initialize(community, release, request)
        @community = community
        @release = release
        @request = request
      end

      def verdict
        asks = @request.asks
        return Held.new(tag, asks) if asks.any?

        @request.failed? ? failed(Failures.new(@community.events(@request), @release.published)) : Waiting.new
      end

      private

      def tag = @release.tag

      def failed(failures)
        repeated = failures.repeated
        said = "Microsoft's check of #{@request} failed"
        return Again.new(tag, said, failures.last) if repeated.empty?

        Held.new(tag, ["#{said} a third time, with the label #{repeated.join(', ')}"])
      end
    end
  end
end
