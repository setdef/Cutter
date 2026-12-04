# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class SoleLayout
      # The changelog the workflows read by default.
      CHANGELOG = "CHANGELOG.md"

      def initialize(changelog)
        @changelog = changelog
      end

      def settings = @changelog == CHANGELOG ? {} : { "changelog" => @changelog }

      def choice = "one project, with #{Printable.name(@changelog)}"
    end
  end
end
