# frozen_string_literal: true

require "uri"
require_relative "undoing"

module Cutter
  module RecipesAccount
    class Guard
      # An environment takes runs of the branches and tags whose names match a
      # rule of its own.
      OWN_RULES = { deployment_branch_policy: { protected_branches: false, custom_branch_policies: true } }.freeze

      def initialize(hub, repository, name)
        @gh = hub
        @path = "repos/#{repository}/environments/#{URI.encode_uri_component(name)}"
      end

      def set(rules)
        # One that is there has the rules that a person gave it.
        make(rules) unless @gh.api("GET", @path).found
      end

      private

      def make(rules)
        @gh.api("PUT", @path, OWN_RULES).check
        # Half of the rules would keep runs out that the project needs, and
        # the next run of the command would leave them so.
        Undoing.new { @gh.api("DELETE", @path) }.around do
          rules.each { |rule| @gh.api("POST", "#{@path}/deployment-branch-policies", rule).check }
        end
      end
    end
  end
end
