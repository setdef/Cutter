# frozen_string_literal: true

module Cutter
  module CommandLine
    class InitText
      def initialize(out, quiet)
        @out = out
        @quiet = quiet
      end

      def finish(_document, said, nexts) = @out.print([*said, *(nexts unless @quiet)].join("\n"))
    end
  end
end
