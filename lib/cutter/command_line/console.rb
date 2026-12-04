# frozen_string_literal: true

require "stringio"
require_relative "palette"

module Cutter
  module CommandLine
    class Console
      def initialize(env, out, err, input)
        @env = env
        @out = out
        @err = err
        @input = input
      end

      # @dynamic out, err, input
      attr_reader :out, :err, :input

      def debug?(said)
        # `DEBUG` asks for what --debug shows, as many programs read it,
        # unless it is empty.
        said.debug? || set?("DEBUG")
      end

      def trace(said) = debug?(said) ? @err : StringIO.new

      def palette(stream, said) = Palette.new(colors?(stream, said) ? Palette::ANSI : {})

      private

      def colors?(stream, said)
        # no-color.org: NO_COLOR, unless it is empty, turns color off, and
        # force-color.org: FORCE_COLOR, unless it is empty, turns it on for
        # any stream. Each stream is checked apart, so that a person sees
        # the color of standard error while standard output goes to a pipe.
        return false if said.no_color? || set?("NO_COLOR")

        set?("FORCE_COLOR") || (@env["TERM"] != "dumb" && stream.tty?)
      end

      def set?(name) = !@env[name].to_s.empty?
    end
  end
end
