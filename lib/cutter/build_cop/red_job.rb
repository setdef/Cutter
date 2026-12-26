# frozen_string_literal: true

require_relative "stretch"
require_relative "verbatim"

module Cutter
  module BuildCop
    class RedJob
      # @dynamic ending
      attr_reader :ending

      def initialize(name, ending = :failed, ended = nil, started = nil)
        @name = name
        @ending = ending
        @stretch = Stretch.new(started, ended)
      end

      def started = @stretch.started

      def ended = @stretch.ended

      def to_s = @name

      def beside?(pass) = pass.to_s == @name && @stretch.beside?(pass.stretch)

      def outlasts?(pass)
        started = pass.started
        last = ended
        pass.to_s == @name && started && last ? started < last : false
      end

      def on_a_line = Verbatim.new(@name).on_a_line

      def in_markdown = Verbatim.new(@name).to_s
    end
  end
end
