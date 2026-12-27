# frozen_string_literal: true

require_relative "inquiry"
require_relative "place"
require_relative "settled"
require_relative "taken"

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
        taken = Taken.new(@community, @account, identifier)
        recent = releases.select { it.published > @since }
        recent.map { verdict(identifier, it, taken) }
      end

      private

      def verdict(identifier, release, taken)
        version = release.version
        # A newer release that couldn't be proposed takes nothing's place.
        return Settled.new(release.tag) if taken.past?(version)

        place = Place.new(version, taken.newest(version))

        history = @community.history("#{@account}:#{place.branch(identifier)}")
        Inquiry.new(@community, identifier, release, history).verdict
      end
    end
  end
end
