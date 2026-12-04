# frozen_string_literal: true

require "json"
require_relative "input_list"

module Cutter
  module CommandLine
    class InitAnswer
      def initialize(name, draft)
        @name = name
        @draft = draft
        @moves = draft.moves
      end

      def write(out, options) = out.print(options.format == "json" ? "#{JSON.pretty_generate(to_h)}\n" : lines(options))

      def to_h
        { path: @name, written: true, text: @draft.text, delete: @moves.deleted.map { it.to_h.except(:reason) },
          keep: @moves.kept.map(&:to_h), add: @draft.jobs&.lines }
      end

      private

      def lines(options)
        # clig.dev: tell the person what changed, and suggest what to run
        # next.
        "Wrote #{@name}.\n#{deleted.text}#{kept.text}#{@draft.jobs&.text}#{"\n#{nexts}\n" unless options.quiet?}"
      end

      def deleted = InputList.new("Delete these inputs from your workflows, which #{@name} holds now:", @moves.deleted)

      def kept
        InputList.new("Keep these inputs. Cutter reads the release settings, and the build cop's, each all from " \
                      "#{@name} or all from the inputs, so one that can't move keeps the others with it:", @moves.kept)
      end

      def nexts
        todo = @moves.deleted.any? ? "delete those inputs" : ("add those jobs" if @draft.jobs)
        return "Next, run cutter lint to check it, then commit #{@name} and push it." unless todo

        "Next, #{todo}, run cutter lint to check #{@name}, then commit your changes and push them."
      end
    end
  end
end
