# frozen_string_literal: true

require "json"
require_relative "connect_text"

module Cutter
  module CommandLine
    class ConnectJson
      def initialize(out, err)
        @out = out
        # The plan is for the person who confirms it, who may send the
        # document to a file.
        @text = ConnectText.new(err, false)
      end

      def plan(...) = @text.plan(...)

      def made(connection) = @text.made(connection)

      def finish(document, nexts) = @out.puts(JSON.pretty_generate(document.merge(next: nexts)))
    end
  end
end
