# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class DeployKeys
      def initialize(hub, repository)
        @gh = hub
        @path = "repos/#{repository}/keys"
      end

      def titled(title) = @gh.api("GET", "#{@path}?per_page=100").json.select { it["title"] == title }

      def add(title, key) = @gh.api("POST", @path, { title:, key:, read_only: false }).json

      def delete(key) = @gh.api("DELETE", "#{@path}/#{key.fetch('id')}").check
    end
  end
end
