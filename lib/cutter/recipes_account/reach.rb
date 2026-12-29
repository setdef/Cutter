# frozen_string_literal: true

require_relative "clones"
require_relative "gh"
require_relative "person"
require_relative "reading"
require_relative "survey"

module Cutter
  module RecipesAccount
    class Reach
      def initialize(project, github: "https://api.github.com", server: "https://github.com", program: "gh")
        @console = project.console
        @hub = Gh.new(log, program:)
        @survey = Survey.new(Reading.of(hub, github, log), project)
        @server = server
      end

      # @dynamic survey, hub
      attr_reader :survey, :hub

      def person = Person.new(@console, hub)

      def clones(repository, kind) = Clones.new("#{@server}/#{repository}.git", kind, log)

      private

      def log = @console.err
    end
  end
end
