# frozen_string_literal: true

require "uri"
require_relative "../unpublishable"
require_relative "kept_secret"
require_relative "new_rules"
require_relative "task"
require_relative "undoing"
require_relative "waits"

module Cutter
  module RecipesAccount
    class Guard
      # An environment takes runs of the branches and tags whose names match a
      # rule of its own.
      OWN_RULES = { protected_branches: false, custom_branch_policies: true }.freeze

      def initialize(hub, repository, name)
        @gh = hub
        @name = name
        @path = "repos/#{repository}/environments/#{URI.encode_uri_component(name)}"
        @limited = false
      end

      def task(rules)
        shown = rules.map { it.fetch(:name) }.join(", ")
        todo = "make or limit it for runs of #{shown} alone, unless it has branch rules"
        Task.new("environment #{@name}", todo, "it has branch rules") { set(rules) }
      end

      def set(rules)
        found = state
        # One with branch rules has those that a person gave it. GitHub makes
        # one with none for a workflow that refers to it.
        limit(rules, found) unless found&.fetch("deployment_branch_policy", nil)
        @limited = true
      end

      def there? = state ? true : false

      def keeping(secret) = KeptSecret.new(secret, self)

      def admit
        return if @limited

        raise Unpublishable, "not stored, since the environment #{@name} isn't limited to some branches yet"
      end

      private

      def state = @gh.api("GET", @path).found

      def limit(rules, found)
        waits = Waits.of(found)
        put(OWN_RULES, waits).check
        add(rules) { |made| found ? open_again(made, waits) : @gh.api("DELETE", @path) }
      end

      def add(rules)
        made = NewRules.new(@gh, @path)
        # Half of the rules would keep runs out that the project needs, and
        # the next run of the command would leave them so.
        Undoing.new { yield made }.around { made.add(rules) }
      end

      def open_again(made, waits)
        # GitHub's docs don't say that it drops them with the setting.
        made.delete
        put(nil, waits)
      end

      def put(policy, waits) = @gh.api("PUT", @path, { deployment_branch_policy: policy, **waits })
    end
  end
end
