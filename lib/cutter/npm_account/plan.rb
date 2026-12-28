# frozen_string_literal: true

require_relative "../command_line/closing"
require_relative "stay"

module Cutter
  module NpmAccount
    class Plan
      ASKS = "npm asks for your second factor before it changes anything."
      KEPT = "npm trusted the workflow for each of them before, and a version came from it. Nothing is left to do."
      AGAIN = "Put right what npm says, and run this again. It goes on from here."

      def initialize(project, environment, setups, stay)
        @project = project
        @environment = environment
        @setups = setups
        @stay = stay
      end

      # @dynamic project
      attr_reader :project

      def tasks = [@environment, *@setups]

      def notes = [@stay.note, ASKS]

      def open = @stay.start

      def close = @stay.finish

      def closing = CommandLine::Closing.new([@setups.any?(&:renewed?) ? release : KEPT], [AGAIN])

      private

      def release
        "Next, release a version by #{@stay.last_day}, or run the npm job of your last release again. npm forgets a " \
          "setup that publishes nothing for #{Stay::DAYS} days, and then you run this again. The first version makes " \
          "it last."
      end
    end
  end
end
