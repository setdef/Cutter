# frozen_string_literal: true

require_relative "../unpublishable"
require_relative "environment"
require_relative "kept_secret"
require_relative "limiting"
require_relative "protected_only"
require_relative "task"

module Cutter
  module RecipesAccount
    class Guard
      def initialize(hub, repository, name)
        @gh = hub
        @environment = Environment.new(repository, name)
        @limited = false
      end

      def task(rules)
        shown = rules.map { it.fetch(:name) }.join(", ")
        todo = "make or limit it for runs of #{shown} alone, unless it has branch rules"
        Task.new("environment #{@environment.name}", todo, "it has branch rules") { set(rules) }
      end

      def set(rules)
        found = state
        # One with branch rules has those that a person gave it. GitHub makes
        # one with none for a workflow that refers to it.
        policy = found&.fetch("deployment_branch_policy", nil)
        policy ? keep(policy, rules) : Limiting.new(@gh, @environment.path, found).add(rules)
        @limited = true
      end

      def there? = state ? true : false

      def keeping(secret) = KeptSecret.new(secret, self)

      def admit
        return if @limited

        raise Unpublishable, "not stored, since the environment #{@environment.name} isn't limited to some branches yet"
      end

      private

      def state = @gh.api("GET", @environment.path).found

      def keep(policy, rules)
        return unless policy.fetch("protected_branches")

        # The first rule is for the mainline branch, whose runs release.
        ProtectedOnly.new(@gh, @environment.repository).check(rules.fetch(0).fetch(:name))
      end
    end
  end
end
