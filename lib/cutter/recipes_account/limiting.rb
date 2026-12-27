# frozen_string_literal: true

require_relative "new_rules"
require_relative "undoing"
require_relative "waits"

module Cutter
  module RecipesAccount
    class Limiting
      # An environment takes runs of the branches and tags whose names match a
      # rule of its own.
      OWN_RULES = { protected_branches: false, custom_branch_policies: true }.freeze

      def initialize(hub, path, found)
        @gh = hub
        @path = path
        @found = found
      end

      def add(rules)
        waits = Waits.of(@found)
        put(OWN_RULES, waits).check
        whole(waits) { it.add(rules) }
      end

      private

      def whole(waits)
        made = NewRules.new(@gh, @path)
        # Half of the rules would keep runs out that the project needs, and
        # the next run of the command would leave them so.
        Undoing.new { undo(made, waits) }.around { yield made }
      end

      def undo(made, waits)
        return @gh.api("DELETE", @path) unless @found

        # GitHub's docs don't say that it drops them with the setting.
        made.delete
        put(nil, waits)
      end

      def put(policy, waits) = @gh.api("PUT", @path, { deployment_branch_policy: policy, **waits })
    end
  end
end
