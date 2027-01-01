# frozen_string_literal: true

require_relative "upload"

module Cutter
  module NpmAccount
    class Command
      # npm waits this many milliseconds for an answer.
      WAIT = 60_000

      def initialize(words)
        @words = words
        @uploads = words.select { File.absolute_path?(it) }.to_h { [it, Upload.new(it)] }
      end

      def to_a = @words

      def to_s = @words.map { @uploads.fetch(it, it) }.join(" ")

      def limit
        # npm has one timer for a request, which runs while npm sends a package
        # and ends the upload even when it is still moving. So the limit has to
        # leave time for all of it.
        wait = WAIT + @uploads.values.sum(&:time)
        { "NPM_CONFIG_FETCH_TIMEOUT" => wait.to_s, "NPM_CONFIG_FETCH_RETRIES" => "1" }
      end
    end
  end
end
