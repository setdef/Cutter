# frozen_string_literal: true

module Cutter
  module BuildCop
    class TrialBranches
      def initialize(github)
        @github = github
        @stopped = []
        @claims = Hash.new { |claims, owner| claims[owner] = [] }
      end

      def any? = names.any?

      def there?(name) = names.include?(name)

      def created(name) = names << name

      def deleted(name) = names.delete(name)

      def stop(github, runs)
        # GitHub refuses to cancel a run that a step before this one stopped.
        going = runs.map(&:id) - @stopped
        going.each { github.cancel_run(it) }
        @stopped += going
      end

      def claim(owner, claim) = @claims[owner] << claim

      def claimed?(name, owner) = @claims.except(owner).values.flatten.any? { it.on?(name) }

      private

      def names
        # Two steps of one run may share a branch, so what GitHub has changes as
        # each of them creates it or deletes it.
        @names ||= @github.bisect_branches.dup
      end
    end
  end
end
