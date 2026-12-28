# frozen_string_literal: true

require_relative "stay"

module Cutter
  module NpmAccount
    class Plan
      ASKS = "npm asks for your second factor before it changes anything."
      KEPT = "npm trusted the workflow for each of them before, and a version came from it. Nothing is left to do."
      AGAIN = "Put right what npm says, and run this again. It goes on from here."

      def initialize(project, note, tasks, stay)
        @project = project
        @note = note
        @tasks = tasks
        @stay = stay
      end

      # @dynamic project, tasks
      attr_reader :project, :tasks

      def notes = [@note, @stay.note, ASKS].compact

      def open = @stay.start

      def close = @stay.finish

      def nexts(whole) = [{ true => @tasks.any?(&:renewed?) ? release : KEPT, false => AGAIN }.fetch(whole)]

      private

      def release
        "Next, release a version by #{@stay.last_day}, or run the npm job of your last release again. npm forgets a " \
          "setup that publishes nothing for #{Stay::DAYS} days, and then you run this again. The first version makes " \
          "it last."
      end
    end
  end
end
