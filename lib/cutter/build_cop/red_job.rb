# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class RedJob
      # When the job ran, and its ID in that attempt.
      Execution = Data.define(:id, :started, :ended)
      private_constant :Execution

      # @dynamic ending
      attr_reader :ending

      def initialize(name, ending = :failed, ended = nil, started = nil, id: 0)
        @name = name
        @ending = ending
        @execution = Execution.new(id:, started:, ended:)
      end

      def id = @execution.id

      def started = @execution.started

      def ended = @execution.ended

      def to_s = @name

      def before?(pass) = @ending == :failed && of?(pass) && pass.since?(ended)

      def since?(pass) = of?(pass) && pass.by?(started)

      def on_a_line = Verbatim.new(@name).on_a_line

      def in_markdown = Verbatim.new(@name).to_s

      private

      def of?(pass) = pass.to_s == @name
    end
  end
end
