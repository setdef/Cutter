# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class RedJob
      # @dynamic ending, ended, started
      attr_reader :ending, :ended, :started

      def initialize(name, ending = :failed, ended = nil, started = nil)
        @name = name
        @ending = ending
        @ended = ended
        @started = started
      end

      def to_s = @name

      def before?(pass) = @ending == :failed && of?(pass) && pass.since?(@ended)

      def since?(pass) = of?(pass) && pass.by?(@started)

      def on_a_line = Verbatim.new(@name).on_a_line

      def in_markdown = Verbatim.new(@name).to_s

      private

      def of?(pass) = pass.to_s == @name
    end
  end
end
