# frozen_string_literal: true

module Cutter
  module NpmAccount
    class FirstVersions
      # npm tells a stranger that it doesn't have a package which only some
      # accounts may install.
      RESTRICTED = "npm has it, and shows it only to accounts that may install it; Cutter publishes public " \
                   "packages alone"

      def initialize(account, registry, builds)
        @account = account
        @registry = registry
        @builds = builds
      end

      def version(name) = @builds.named(name)&.version || "its first version"

      def put(name)
        problem = tried(name)
        @builds.missed(name) if problem
        problem
      end

      private

      def tried(name)
        # A first version would take the `latest` of a package that is in use.
        reply = asked("view", name, name, "name")
        return reply.problem || RESTRICTED unless reply.missing?

        package = @builds.named(name)
        package ? published(package) : "the run of your newest release built no package of that name"
      end

      def published(package)
        @builds.fault(package) ||
          # npm signs where a package was built only in a workflow.
          asked("publish", package.name, package.path, "--access", "public", "--tag", "latest",
                "--provenance=false").problem
      end

      def asked(command, name, *words) = @account.ask(command, *words, *@registry.setting(name))
    end
  end
end
