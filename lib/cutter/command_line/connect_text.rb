# frozen_string_literal: true

require_relative "table"

module Cutter
  module CommandLine
    class ConnectText
      def initialize(out, quiet)
        @out = out
        @quiet = quiet
      end

      def plan(heading, rows, notes)
        @out.print(Table.new(heading, rows))
        @out.puts(*notes)
        # The person reads the plan before a login opens in a browser.
        @out.flush
      end

      def made(connection) = @out.puts(connection.line)

      def finish(_document, nexts)
        @out.puts("", *nexts) unless @quiet || nexts.empty?
      end
    end
  end
end
