# frozen_string_literal: true

require_relative "upload"

module Cutter
  module NpmAccount
    class Command
      # npm waits this many milliseconds for an answer.
      LIMIT = { "NPM_CONFIG_FETCH_TIMEOUT" => "60000", "NPM_CONFIG_FETCH_RETRIES" => "1" }.freeze

      def initialize(words)
        @words = words
        @uploads = words.select { File.absolute_path?(it) }.to_h { [it, Upload.new(it)] }
      end

      def to_a = @words

      def to_s = @words.map { @uploads.fetch(it, it) }.join(" ")

      def limit = LIMIT
    end
  end
end
