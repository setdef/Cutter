# frozen_string_literal: true

require "json"
require_relative "unreadable"

module Cutter
  module Npm
    class Manifest
      # A name that npm takes for a new package. It goes into the path of a
      # request, so nothing else may.
      NAME = %r{\A(?:@[a-z0-9~-][a-z0-9._~-]*/)?[a-z0-9~-][a-z0-9._~-]*\z}

      # The fields whose packages npm installs beside this one.
      REQUIRED = %w[dependencies optionalDependencies].freeze

      # A repository on GitHub, in the forms npm reads: its shorthands, and
      # each kind of address that git takes.
      GITHUB = %r{\A(?:github:|(?:[a-z+]+://)?(?:[^@/]+@)?github\.com[:/])?
                  (?<path>[\w.-]+/[\w.-]+?)(?:\.git)?/?(?:\#.*)?\z}x

      def self.read(text)
        new(JSON.parse(text))
      rescue JSON::ParserError
        raise Unreadable, "holds a package.json that is no JSON"
      end

      def initialize(document)
        @document = document.is_a?(Hash) ? document : {}
        raise Unreadable, "states a name that npm takes for no package: #{name.inspect}" unless NAME.match?(name)
        raise Unreadable, "states no version" if version.empty?
      end

      def name = @document["name"].to_s

      def version = @document["version"].to_s

      def needs
        # Packages that go together require each other at exactly their
        # version, as Fledge's main package does its platforms'.
        REQUIRED.flat_map { mapping(it).select { |_, wanted| wanted == version }.keys }
      end

      def closed
        # npm answers that it doesn't have such a package to everyone without a
        # login, and a workflow's token reads none.
        access = mapping("publishConfig").fetch("access", "public")
        return if access == "public"

        "#{name} has the access #{access} in its publishConfig, so npm shows its versions to nobody without a " \
          "login; Cutter publishes public packages alone"
      end

      def repository
        stated = mapping("repository").fetch("url") { @document["repository"] }
        GITHUB.match(stated.to_s)&.[](:path)
      end

      private

      def mapping(field)
        found = @document[field]
        found.is_a?(Hash) ? found : {}
      end
    end
  end
end
