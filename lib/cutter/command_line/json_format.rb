# frozen_string_literal: true

require "json"

module Cutter
  module CommandLine
    class JsonFormat
      def initialize(out, _quiet, _palette)
        @out = out
      end

      def write(report) = @out.puts(JSON.pretty_generate(report.to_h))
    end
  end
end
