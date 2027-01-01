# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Command
      # npm waits this many milliseconds for an answer.
      LIMIT = { "NPM_CONFIG_FETCH_TIMEOUT" => "60000", "NPM_CONFIG_FETCH_RETRIES" => "1" }.freeze

      def initialize(words)
        @words = words
      end

      def to_a = @words

      def to_s
        # Only the end of the path to a package says anything to a person.
        @words.map { File.absolute_path?(it) ? File.basename(it) : it }.join(" ")
      end

      def limit = LIMIT
    end
  end
end
