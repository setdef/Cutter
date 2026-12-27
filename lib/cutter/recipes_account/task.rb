# frozen_string_literal: true

require_relative "../command_line/relayed"

module Cutter
  module RecipesAccount
    class Task
      def initialize(package, todo, done, &work)
        @package = package
        @todo = todo
        @done = done
        @work = work
      end

      # @dynamic package, todo, done
      attr_reader :package, :todo, :done

      def run = CommandLine::Relayed.told { @work.call }
    end
  end
end
