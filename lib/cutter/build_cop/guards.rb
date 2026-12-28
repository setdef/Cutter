# frozen_string_literal: true

require_relative "guard"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Guards
      # The end of a release branch's name, after a package's prefix.
      LINE = %r{release/[^/]*\z}

      def initialize(guarded, now)
        @guarded = guarded
        @wait = RunnerWait.new(now)
      end

      def of(pushed, batched, github)
        kept(batched.names | pushed.names, github).map do |name|
          Guard.new(pushed.branch(name, @wait), batched.branch(name, @wait))
        end
      end

      private

      def kept(names, github)
        # GitHub goes on listing the runs of a release branch that somebody
        # deleted, and a step for it would fail the run or make it again.
        lines, others = names.select { @guarded.include?(it) }.partition { LINE.match?(it) }
        (there(lines, github) + others).sort
      end

      def there(lines, github)
        prefixes = lines.map { it.sub(LINE, "") }.uniq
        lines & prefixes.flat_map { github.line_tips(it).keys }
      end
    end
  end
end
