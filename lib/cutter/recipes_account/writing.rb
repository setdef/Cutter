# frozen_string_literal: true

require_relative "task"

module Cutter
  module RecipesAccount
    class Writing
      def initialize(recipe, version)
        @recipe = recipe
        @version = version
      end

      def task(hub, repository)
        path = @recipe.path
        Task.new(path, "write it for #{@version}", "it installs #{@version}") do
          # GitHub takes this for a new file alone, so that a recipe somebody
          # wrote meanwhile stays.
          hub.api("PUT", "repos/#{repository}/contents/#{path}", body).check
        end
      end

      private

      def body = { message: "#{@recipe.name} #{@version}", content: [@recipe.text].pack("m0") }
    end
  end
end
