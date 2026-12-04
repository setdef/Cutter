# frozen_string_literal: true

module Cutter
  module CommandLine
    module Outcomes
      def self.of(options, name, text) = (options.dry_run? ? DryRun : Written).new(name, text)

      class Written
        def initialize(name, text)
          @name = name
          @text = text
        end

        # @dynamic name, text
        attr_reader :name, :text

        def written? = true

        def put(target) = target.write(@text)

        def head = "Wrote #{@name}.\n"

        def holds = "holds now"

        def next_step(todo)
          return "Next, run cutter lint to check it, then commit #{@name} and push it." unless todo

          "Next, #{todo}, run cutter lint to check #{@name}, then commit your changes and push them."
        end
      end

      class DryRun < Written
        def written? = false

        def put(_target) = nil

        def head = "Would write #{name}:\n\n#{text.gsub(/^/, '  ')}"

        def holds = "would hold"

        def next_step(_todo) = "Next, run cutter init without --dry-run to write #{name}."
      end
    end
  end
end
