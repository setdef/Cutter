# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module NpmAccount
    class Login
      # What npm says to somebody it doesn't know, or no longer does.
      STRANGER = %w[ENEEDAUTH E401].freeze
      LEFT = "npm didn't end the login that cutter made, which no program on this computer has any more; end it at " \
             "https://www.npmjs.com/settings/~/tokens"

      def self.there?(shell)
        reply = shell.run(%w[whoami])
        return true if reply.done?
        return false if STRANGER.include?(reply.code)

        raise CommandLine::Refusal, "can't tell whether you are logged in to npm: #{reply.problem}"
      end

      def initialize(shell, err)
        @shell = shell
        @err = err
      end

      def start
        @shell.log_in or raise CommandLine::Refusal, "npm didn't log you in; run this again"
      end

      def give_back
        reply = @shell.run(%w[logout])
        # A person who stopped the login never had one.
        @err.puts(reply.done? ? "You are logged out of npm again." : LEFT) unless reply.code == "ENEEDAUTH"
      end
    end
  end
end
