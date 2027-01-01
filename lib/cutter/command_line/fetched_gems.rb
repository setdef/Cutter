# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "../unpublishable"

module Cutter
  module CommandLine
    class FetchedGems
      # Why a download failed.
      Failure = Data.define(:reason)

      def initialize(files)
        @files = files
        @fetched = {}
      end

      def fetch(wanted) = wanted.each { @fetched[it] = outcome(it) }

      def bytes(file)
        outcome = @fetched.fetch(file)
        return outcome unless outcome.is_a?(Failure)

        # The push of a gem catches this kind of error, whichever way the
        # download failed.
        raise GitHub::Error, "cutter couldn't download #{file.name}: #{outcome.reason}"
      end

      private

      def outcome(file)
        @files.bytes(file)
      rescue GitHub::Error, Unpublishable
        # The gem that needs the file tells of it, and the others go on.
        Failure.new($ERROR_INFO.to_s)
      end
    end
  end
end
