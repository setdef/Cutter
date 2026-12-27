# frozen_string_literal: true

require "net/http"
require_relative "refusal"

module Cutter
  module RubyGems
    class PushAnswer
      # RubyGems.org refuses a version it has already, whoever pushed it.
      TAKEN = "409"
      # The most of RubyGems.org's words a message holds.
      SAID = 200

      def initialize(request, answer)
        @request = request
        @answer = answer
      end

      def pushed? = @answer.is_a?(Net::HTTPSuccess)

      def taken? = @answer.code == TAKEN

      def refusal = Refusal.answered(@request, @answer, said)

      private

      def said
        # RubyGems.org answers a push with a line of plain text, such as "You
        # are not allowed to push this gem."
        @answer.body.to_s.dup.force_encoding(Encoding::UTF_8).scrub.lines.first.to_s.strip[0, SAID].to_s
      end
    end
  end
end
