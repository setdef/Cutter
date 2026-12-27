# frozen_string_literal: true

require "json"
require "net/http"
require_relative "refusal"

module Cutter
  module RubyGems
    class Reply
      # The most of RubyGems.org's words a message holds.
      SAID = 200

      def initialize(asked, answer)
        @asked = asked
        @answer = answer
      end

      def code = @answer.code

      def success? = @answer.is_a?(Net::HTTPSuccess)

      def granted = success? ? self : raise(refusal)

      def text = @answer.body.to_s.dup.force_encoding(Encoding::UTF_8).scrub

      def json
        JSON.parse(@answer.body.to_s)
      rescue JSON::ParserError
        nil
      end

      def list
        # Something in between, such as a network that wants a login first, may
        # answer for RubyGems.org.
        Array.try_convert(granted.json) || raise(refusal("the answer is no list Cutter can read"))
      end

      def refusal(said = line) = Refusal.answered(@asked, code, said)

      private

      def line
        # RubyGems.org answers most refusals with a line of plain text, such
        # as "You are not allowed to push this gem."
        text.lines.first.to_s.strip[0, SAID].to_s
      end
    end
  end
end
