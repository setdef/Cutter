# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class NewRules
      def initialize(hub, environment)
        @gh = hub
        @path = "#{environment}/deployment-branch-policies"
        @made = []
      end

      def add(rules) = rules.each { @made << @gh.api("POST", @path, it).json }

      def delete = @made.each { @gh.api("DELETE", "#{@path}/#{it.fetch('id')}") }
    end
  end
end
