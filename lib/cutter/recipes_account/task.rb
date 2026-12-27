# frozen_string_literal: true

require_relative "../command_line/relayed"

module Cutter
  module RecipesAccount
    class Task
      def initialize(package, todo, done, &work)
        @package = package
        @todo = todo
        # The work may find more to say, and adds it.
        @done = [done]
        @work = work
      end

      # @dynamic package, todo
      attr_reader :package, :todo

      def done = @done.uniq.join("; ")

      def run = CommandLine::Relayed.told { @work.call(@done) }
    end
  end
end
