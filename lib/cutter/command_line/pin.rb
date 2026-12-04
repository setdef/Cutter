# frozen_string_literal: true

module Cutter
  module CommandLine
    class Pin
      def initialize(commit, label)
        @commit = commit
        @label = label
      end

      # @dynamic commit, label
      attr_reader :commit, :label

      def schema
        return unless @commit

        "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/#{@commit}/schema/" \
          "cutter.schema.json"
      end
    end
  end
end
