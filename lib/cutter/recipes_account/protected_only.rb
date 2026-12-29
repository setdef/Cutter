# frozen_string_literal: true

require "uri"
require_relative "../unpublishable"

module Cutter
  module RecipesAccount
    class ProtectedOnly
      NONE = "it takes runs of protected branches alone, which lets every branch in while no branch has a branch " \
             "protection rule, and GitHub shows none for %<trunk>s; add one for %<trunk>s, or choose Selected " \
             "branches and tags for the environment, and run this again"

      def initialize(hub, repository)
        @gh = hub
        @repository = repository
      end

      def check(trunk)
        # GitHub's list of protected branches counts rulesets too, and its docs
        # don't say that this setting of an environment does.
        path = "repos/#{@repository}/branches/#{URI.encode_uri_component(trunk)}/protection"
        raise Unpublishable, format(NONE, trunk:) unless @gh.api("GET", path).found_json
      end
    end
  end
end
