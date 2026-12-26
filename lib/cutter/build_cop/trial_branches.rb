# frozen_string_literal: true

module Cutter
  module BuildCop
    class TrialBranches
      def initialize(github)
        @github = github
      end

      def any? = names.any?

      def there?(name) = names.include?(name)

      def created(name) = names << name

      def deleted(name) = names.delete(name)

      private

      def names
        # Two steps of one run may share a branch, so what GitHub has changes as
        # each of them creates it or deletes it.
        @names ||= @github.bisect_branches.dup
      end
    end
  end
end
