# frozen_string_literal: true

require_relative "set_up"

module Cutter
  module CommandLine
    class ShownSetUp < SetUp
      # What `cutter init --dry-run` says in place of doing it.
      RUN = "Next, run cutter init without --dry-run to write them.\n"

      def put
        # Nothing is written.
      end

      private

      def writings = written.map { "Would write #{it.shown}" }

      def nexts = written.any? ? RUN : super
    end
  end
end
