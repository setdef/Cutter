# frozen_string_literal: true

require "json"

module Cutter
  module Npm
    class Placeholder
      # Below every release, so that the first one takes its place.
      VERSION = "0.0.0-setup"
      # A version that the package never gets. Every package manager stops at
      # a dependency it can't find, where pnpm installs a package that is for
      # another system.
      NEVER = "0.0.0-not-released-yet"

      def initialize(name, repository)
        @name = name
        @address = "https://github.com/#{repository}"
      end

      def write(folder)
        File.write(File.join(folder, "package.json"), JSON.pretty_generate(manifest))
        File.write(File.join(folder, "README.md"), "# #{@name}\n\n#{description}\n\nIts source is at <#{@address}>.\n")
      end

      private

      def manifest
        { name: @name, version: VERSION, description:, repository: { type: "git", url: @address },
          dependencies: { @name => NEVER } }
      end

      def description = "No version of #{@name} is out yet. This is a placeholder, and can't be installed."
    end
  end
end
