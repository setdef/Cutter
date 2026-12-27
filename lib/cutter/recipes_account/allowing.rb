# frozen_string_literal: true

module Cutter
  module RecipesAccount
    module Allowing
      def self.at(owner)
        "an owner of it turns them on under Deploy keys, at " \
          "https://github.com/organizations/#{owner}/settings/member_privileges, and then you run this again"
      end
    end
  end
end
