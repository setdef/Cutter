# frozen_string_literal: true

require "json"
require "net/http"
require_relative "refusal"

module Cutter
  module RubyGems
    class KeyAnswer
      KEYLESS = "the answer holds no key Cutter can read"

      def initialize(request, answer)
        @request = request
        @answer = answer
      end

      def key
        # A message may go into an issue, where the runner hides nothing, so
        # it gives the status alone, and none of an answer about the token.
        raise refusal unless @answer.is_a?(Net::HTTPCreated)

        held or raise refusal(KEYLESS)
      end

      private

      def held = String.try_convert(Hash.try_convert(parsed).to_h["rubygems_api_key"])

      def parsed
        JSON.parse(@answer.body.to_s)
      rescue JSON::ParserError
        nil
      end

      def refusal(said = "") = Refusal.answered(@request, @answer, said)
    end
  end
end
