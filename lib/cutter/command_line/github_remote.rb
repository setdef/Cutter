# frozen_string_literal: true

require_relative "refusal"

module Cutter
  module CommandLine
    class GitHubRemote
      # The address of a repository on github.com, in each form git takes.
      ADDRESS = %r{\A(?:(?:https|ssh|git)://)?(?:[^@/]+@)?github\.com(?::\d+/|[:/])
                   (?<name>[\w.-]+/[\w.-]+?)(?:\.git)?/?\z}ix

      def initialize(address)
        @address = address
      end

      def name
        ADDRESS.match(@address)&.[](:name) ||
          raise(Refusal, "the clone's remote origin is no repository on github.com, so cutter can't tell which " \
                         "repository to connect; set it with git remote set-url origin URL")
      end
    end
  end
end
