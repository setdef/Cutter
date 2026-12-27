# frozen_string_literal: true

require "psych"
require_relative "installers"
require_relative "unready"

module Cutter
  module WinGet
    class FirstManifests
      SCHEMA = "1.28.0"
      LOCALE = "en-US"
      # How many characters WinGet takes for the line about a package.
      DESCRIPTION = 3..256

      def initialize(identifier, version, about)
        @identifier = identifier
        @version = version
        @about = about
      end

      def to_h(assets, contents)
        [manifest("version", [], { "DefaultLocale" => LOCALE }),
         manifest("defaultLocale", ["locale", LOCALE], { "PackageLocale" => LOCALE, **described }),
         manifest("installer", ["installer"], { "Installers" => Installers.new(assets, contents).to_a })].to_h
      end

      private

      def manifest(type, kind, fields)
        document = { "PackageIdentifier" => @identifier.to_s, "PackageVersion" => @version, **fields,
                     "ManifestType" => type, "ManifestVersion" => SCHEMA }
        [@identifier.file(kind), "# yaml-language-server: $schema=https://aka.ms/winget-manifest.#{type}.#{SCHEMA}" \
                                 ".schema.json\n#{Psych.dump(document).delete_prefix("---\n")}"]
      end

      def described
        { "Publisher" => @identifier.publisher, "PackageName" => @identifier.app, "PackageUrl" => address,
          "License" => license, "ShortDescription" => description }
      end

      def address = @about.fetch(:address)

      def license
        found = @about.fetch(:license)
        raise Unready, "GitHub finds no license in #{address}, and WinGet asks for one" if found.empty?

        found
      end

      def description
        found = @about.fetch(:description)
        return found if DESCRIPTION.cover?(found.size)

        raise Unready, "#{address} has no description of 3 to 256 characters, which WinGet shows people"
      end
    end
  end
end
