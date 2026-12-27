# frozen_string_literal: true

require_relative "key_answer"

module Cutter
  module RubyGems
    class SignInAnswer
      # How RubyGems.org starts its answer to an account with a second factor
      # that gave no code, which the gem command goes by too.
      WANTED = "You have enabled multifactor authentication"
      KEY = /\Arubygems_\h+\z/

      def initialize(reply)
        @reply = reply
      end

      def code_wanted? = @reply.text.start_with?(WANTED)

      def key
        # An answer may hold a key that Cutter can't read, so no message shows
        # one.
        @reply.granted.text.strip[KEY] or raise @reply.refusal(KeyAnswer::KEYLESS)
      end
    end
  end
end
