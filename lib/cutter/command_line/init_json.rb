# frozen_string_literal: true

require "json"

module Cutter
  module CommandLine
    class InitJson
      def initialize(out)
        @out = out
      end

      def finish(document, _said, _nexts) = @out.puts(JSON.pretty_generate(document))
    end
  end
end
