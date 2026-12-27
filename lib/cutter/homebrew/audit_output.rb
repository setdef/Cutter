# frozen_string_literal: true

require_relative "../unpublishable"

module Cutter
  module Homebrew
    class AuditOutput
      # What Homebrew writes before each fault, with its place, which an
      # earlier version of the formula may have elsewhere.
      FAULT = /^\s+\* (?:line \d+, col \d+: )?(?<said>.+)$/
      # What it writes when it can't load the formula.
      STOP = %r{^Error: (?:[\w.@+-]+/){2}[\w.@+-]+: (?:\S+\.rb:\d+: )?(?<said>.+)$}
      NOTHING = "brew audit failed, and gave no reason that Cutter can read"

      def initialize(text)
        @text = text
      end

      def faults
        found = [FAULT, STOP].flat_map { @text.scan(it).flatten }.map(&:strip).uniq
        # A check that says nothing would find the same in any formula, and must
        # pass none.
        raise Unpublishable, NOTHING if found.empty?

        found
      end
    end
  end
end
