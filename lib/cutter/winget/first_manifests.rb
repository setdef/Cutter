# frozen_string_literal: true

require "psych"
require_relative "installers"

module Cutter
  module WinGet
    class FirstManifests
      SCHEMA = "1.28.0"
      LOCALE = "en-US"

      def initialize(identifier, version, about)
        @identifier = identifier
        @version = version
        @about = about
      end

      def to_h(assets, contents)
        [manifest("version", [], { "DefaultLocale" => LOCALE }),
         manifest("defaultLocale", ["locale", LOCALE], described),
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
        { "PackageLocale" => LOCALE, "Publisher" => @identifier.publisher, "PackageName" => @identifier.app,
          **@about.to_h }
      end
    end
  end
end
