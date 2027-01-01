# frozen_string_literal: true

module Cutter
  module RubyGems
    class PushAnswer
      # RubyGems.org refuses a version it has already, whoever pushed it.
      TAKEN = "409"

      # RubyGems.org answers so past a limit on pushes.
      LIMITED = "429"

      def initialize(reply)
        @reply = reply
      end

      def pushed? = @reply.success?

      def taken? = @reply.code == TAKEN

      def limited? = @reply.code == LIMITED

      def refusal = @reply.refusal
    end
  end
end
