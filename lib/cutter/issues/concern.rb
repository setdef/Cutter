# frozen_string_literal: true

require_relative "account"
require_relative "marker"

module Cutter
  module Issues
    class Concern
      LASTS = "Cutter updates this issue while the problem lasts, and closes it once a later run finds the work done " \
              "or the cause gone."

      # @dynamic marker, title
      attr_reader :marker, :title

      def initialize(key:, title:, happened:, tried:, todo:)
        @marker = Marker.new(key)
        @title = title
        @account = Account.new(happened, tried, todo)
      end

      def body(run) = [@marker.line, @account, "#{run} filed or last updated this issue. #{lasts}"].join("\n\n")

      private

      def lasts = LASTS
    end
  end
end
