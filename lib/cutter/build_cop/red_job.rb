# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class RedJob
      def initialize(name, runner:)
        @name = name
        @runner = runner
      end

      def runnerless? = !@runner

      def to_s = @name

      def on_a_line = Verbatim.new(@name).on_a_line

      def in_markdown = Verbatim.new(@name).to_s
    end
  end
end
