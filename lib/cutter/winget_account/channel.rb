# frozen_string_literal: true

require_relative "../command_line/relayed"
require_relative "../command_line/usage_error"
require_relative "planning"
require_relative "wanted"

module Cutter
  module WinGetAccount
    class Channel
      def initialize(github: "https://api.github.com", program: "gh")
        @github = github
        @program = program
      end

      def plan(words, project)
        raise CommandLine::UsageError, "connect winget takes no package: one account proposes them all" if words.any?

        wanted = Wanted.of(project)
        CommandLine::Relayed.refusing { Planning.new(project, @github, @program).plan(wanted) }
      end
    end
  end
end
