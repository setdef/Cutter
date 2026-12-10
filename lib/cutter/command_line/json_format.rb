# frozen_string_literal: true

require "json"

module Cutter
  module CommandLine
    class JsonFormat
      def initialize(out, _quiet, _palette)
        @out = out
      end

      def write(report)
        # JSON generation escapes the control characters below U+0020, so a
        # name from the caller's repository, such as one with an escape or a
        # line break, reaches the terminal as text and starts no workflow
        # command.
        @out.puts(JSON.pretty_generate(report.to_h))
      end
    end
  end
end
