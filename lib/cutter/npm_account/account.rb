# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module NpmAccount
    class Account
      def initialize(shell, confirmation)
        @shell = shell
        @confirmation = confirmation
      end

      def ask(*words)
        reply = @shell.run(words)
        reply.code == "EOTP" ? confirmed(reply, words) : reply
      ensure
        # npm takes a code once, and refuses a request that repeats it.
        home.forget
      end

      private

      def home = @shell.home

      def confirmed(reply, words)
        home.confirm(@confirmation.code(reply))
        @shell.run(words)
      end
    end
  end
end
