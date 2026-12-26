# frozen_string_literal: true

require_relative "stretch"

module Cutter
  module BuildCop
    class PassedJob
      # @dynamic stretch, id
      attr_reader :stretch, :id

      def initialize(name, started, ended = nil, id: 0)
        @name = name
        @stretch = Stretch.new(started, ended)
        @id = id
      end

      def started = @stretch.started

      def to_s = @name
    end
  end
end
