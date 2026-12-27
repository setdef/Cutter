# frozen_string_literal: true

require_relative "closed_request"
require_relative "open_request"
require_relative "settled"
require_relative "waiting"

module Cutter
  module WinGet
    class Inquiry
      def initialize(community, identifier, release, history)
        @community = community
        @identifier = identifier
        @release = release
        @history = history
      end

      def verdict
        request = @history.first
        # The job files the issue of a release that it couldn't propose.
        request && @community.read(request).adds?(@release.version) ? answer(request) : Waiting.new
      end

      private

      def answer(request)
        fate = request.fate
        return OpenRequest.new(@community, @release, request).verdict if fate.open?

        fate.merged? || taken? ? Settled.new(@release.tag) : ClosedRequest.new(@release, @history).verdict
      end

      def taken? = @community.catalog.versions(@identifier).include?(@release.version)
    end
  end
end
