# frozen_string_literal: true

require_relative "../command_line/relayed"
require_relative "../command_line/usage_error"
require_relative "planning"
require_relative "reach"
require_relative "wanted"

module Cutter
  module RecipesAccount
    class Channel
      def initialize(kind, **places)
        @kind = kind
        @places = places
      end

      def plan(words, project)
        if words.any?
          raise CommandLine::UsageError, "connect #{@kind.job} takes no package: one #{@kind.place} holds them all"
        end

        wanted = Wanted.new(project.job(@kind.workflow), @kind)
        reach = Reach.new(project, **@places)
        CommandLine::Relayed.refusing { Planning.new(reach, @kind, wanted).plan }
      end
    end
  end
end
