# frozen_string_literal: true

module Cutter
  module BuildCop
    class RedJob
      MARKDOWN = /[\\`*_\[\]<>&|~#@:]/

      def initialize(name, runner:)
        @name = name
        @runner = runner
      end

      def runnerless? = !@runner

      def to_s = @name

      def on_a_line = @name.gsub(/[[:cntrl:]\p{Z}]+/, " ").strip

      def in_markdown = on_a_line.gsub(MARKDOWN) { "\\#{it}" }
    end
  end
end
