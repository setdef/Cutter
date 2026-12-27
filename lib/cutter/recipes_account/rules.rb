# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Rules
      def initialize(packages)
        @packages = packages
      end

      def to_a = named("branch", [trunk, *lines]) + named("tag", tags)

      private

      def trunk
        # The packages share one mainline branch.
        @packages.first.tag("").branches.trunk
      end

      def lines
        # GitHub's * matches every character but a slash.
        @packages.map { "#{it.line_prefix}release/*" }
      end

      def tags = @packages.map { it.tag_of("*").to_s }

      def named(type, names) = names.map { { name: it, type: } }
    end
  end
end
