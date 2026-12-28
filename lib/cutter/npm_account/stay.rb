# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "login"

module Cutter
  module NpmAccount
    class Stay
      # The first npm with npm trust.
      OLDEST = [11, 15].freeze
      # npm forgets a trusted publisher that published nothing within 2 days.
      DAYS = 2
      KEPT = "You are logged in to npm already, and stay so."
      LOGIN = "You aren't logged in to npm. This logs you in, and out again at the end."

      def initialize(shell, err)
        @shell = shell
        @now = Time.now
        recent
        @login = (Login.new(shell, err) unless Login.there?(shell))
      ensure
        # A plan that is only shown leaves no folder behind.
        home.remove
      end

      def note = @login ? LOGIN : KEPT

      def last_day = (@now + (DAYS * 24 * 60 * 60)).strftime("%Y-%m-%d %H:%M")

      def start = @login&.start

      def finish
        @login&.give_back
      ensure
        home.remove
      end

      private

      def home = @shell.home

      def recent
        version = @shell.version
        return unless (version.split(".").first(2).map(&:to_i) <=> OLDEST).to_i.negative?

        raise CommandLine::Refusal, "found npm #{version}, and needs 11.15.0 or later; run npm install --global npm"
      end
    end
  end
end
