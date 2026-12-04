# frozen_string_literal: true

require "json"
require_relative "input_list"

module Cutter
  module CommandLine
    class InitAnswer
      def initialize(draft, outcome)
        @draft = draft
        @moves = draft.moves
        @outcome = outcome
      end

      def write(out, options) = out.print(options.format == "json" ? "#{JSON.pretty_generate(to_h)}\n" : lines(options))

      def to_h
        { path: @outcome.name, written: @outcome.written?, text: @outcome.text,
          delete: @moves.deleted.map { it.to_h.except(:reason) }, keep: @moves.kept.map(&:to_h),
          add: @draft.jobs&.lines }
      end

      private

      def lines(options)
        # clig.dev: tell the person what changed, and suggest what to run
        # next.
        "#{@outcome.head}#{InputList.deleted(@moves, @outcome).text}#{InputList.kept(@moves, @outcome).text}" \
          "#{@draft.jobs&.text}#{"\n#{nexts}\n" unless options.quiet?}"
      end

      def nexts = @outcome.next_step(@moves.deleted.any? ? "delete those inputs" : ("add those jobs" if @draft.jobs))
    end
  end
end
