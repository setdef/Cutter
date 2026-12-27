# frozen_string_literal: true

require_relative "channels"
require_relative "connect_json"
require_relative "connect_text"

module Cutter
  module CommandLine
    class ConnectRun
      def self.for(channels)
        known = Channels.new(channels)
        ->(words, options, console) { new(known.work(words, options, console), options, view(options, console)) }
      end

      def self.view(options, console)
        out = console.out
        options.format == "json" ? ConnectJson.new(out, console.err) : ConnectText.new(out, options.quiet?)
      end

      def initialize(work, options, view)
        @work = work
        @options = options
        @view = view
      end

      def answer
        @work.show(@view)
        return @work.leave(@view) if @options.dry_run?

        @work.carry_out(@view)
        @work.finish(@view)
      end
    end
  end
end
