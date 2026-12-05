# frozen_string_literal: true

require_relative "job_lines"
require_relative "pin"
require_relative "written_settings"

module Cutter
  module CommandLine
    class Draft
      def initialize(calls, choice, pin, others = {})
        @calls = calls
        @choice = choice
        @pin = pin
        @others = others
        @written = nil
      end

      def moves = @calls.moves

      def jobs = (JobLines.new(@pin) if @calls.none?)

      def text = WrittenSettings.new(values, schema).text

      def unwritten
        # A file of no setting would leave the workflows on their inputs, as
        # no file does, so init writes none when something couldn't move.
        moves = self.moves
        moves.blocker if written.empty? && moves.deleted.empty?
      end

      private

      def values = written.merge(@others)

      def written = @written ||= layout.merge(moves.values)

      def layout
        answering = @calls.answering
        answering ? @choice.settings_left_to(answering) : @choice.settings
      end

      def schema
        # An editor checks the file against the schema of the Cutter the
        # workflows pin, when they pin one commit.
        Pin.new(@calls.pinned || @pin.commit, @pin.label).schema
      end
    end
  end
end
