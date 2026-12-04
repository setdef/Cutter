# frozen_string_literal: true

require "json"

module Cutter
  module CommandLine
    class InitAnswer
      def initialize(name, text)
        @name = name
        @text = text
      end

      def write(out, options) = out.print(options.format == "json" ? "#{JSON.pretty_generate(to_h)}\n" : lines(options))

      def to_h = { path: @name, written: true, text: @text, delete: [], keep: [], add: nil }

      private

      def lines(options)
        # clig.dev: tell the person what changed, and suggest what to run
        # next.
        nexts = "\nNext, run cutter lint to check it, then commit #{@name} and push it.\n" unless options.quiet?
        "Wrote #{@name}.\n#{nexts}"
      end
    end
  end
end
