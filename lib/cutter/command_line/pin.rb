# frozen_string_literal: true

module Cutter
  module CommandLine
    class Pin
      def initialize(ref, note = nil)
        @ref = ref
        @note = note
      end

      # @dynamic ref
      attr_reader :ref

      def to_s = @note ? "#{@ref} # #{@note}" : @ref.to_s

      def schema
        return unless @ref

        "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/#{@ref}/schema/" \
          "cutter.schema.json"
      end
    end
  end
end
