# frozen_string_literal: true

require "tmpdir"
require_relative "../npm/placeholder"

module Cutter
  module NpmAccount
    class Placeholders
      # npm tells a stranger that it doesn't have a package which only some
      # accounts may install.
      RESTRICTED = "npm has it, and shows it only to accounts that may install it; Cutter publishes public " \
                   "packages alone"

      def initialize(account, registry, repository)
        @account = account
        @registry = registry
        @repository = repository
      end

      def put(name)
        # A placeholder would take the `latest` of a package that is in use.
        reply = asked("view", name, name, "name")
        reply.missing? ? published(name) : reply.problem || RESTRICTED
      end

      private

      def published(name)
        Dir.mktmpdir do |folder|
          Npm::Placeholder.new(name, @repository).write(folder)
          asked("publish", name, folder, "--access", "public", "--tag", "latest").problem
        end
      end

      def asked(command, name, *words) = @account.ask(command, *words, *@registry.setting(name))
    end
  end
end
