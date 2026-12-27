# frozen_string_literal: true

require "uri"

module Cutter
  module RecipesAccount
    Environment = Data.define(:repository, :name)

    class Environment
      # @dynamic repository, name

      def path = "repos/#{repository}/environments/#{URI.encode_uri_component(name)}"
    end
  end
end
