# frozen_string_literal: true

require_relative "inquiry"
require_relative "place"
require_relative "settled"

module Cutter
  module WinGet
    class Inquiries
      # GitHub runs a job of a run again for 30 days.
      DAYS = 30 * 24 * 60 * 60

      def initialize(community, account, now)
        @community = community
        @account = account
        @since = now - DAYS
      end

      def verdicts(identifier, releases)
        versions = releases.map(&:version)
        recent = releases.select { it.published > @since }
        recent.map { verdict(identifier, it, versions.max) }
      end

      private

      def verdict(identifier, release, newest)
        place = Place.new(release.version, newest)
        # A newer release took over the request.
        return Settled.new(release.tag) if place.superseded?

        history = @community.history("#{@account}:#{place.branch(identifier)}")
        Inquiry.new(@community, identifier, release, history).verdict
      end
    end
  end
end
