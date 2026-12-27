# frozen_string_literal: true

require_relative "../version"

module Cutter
  module WinGet
    class Catalog
      # The versions that a tag of Cutter's may have. A package may have
      # others, from before its project used Cutter.
      VERSION = /\A\d+\.\d+\.\d+\z/

      def initialize(shelf)
        @shelf = shelf
      end

      def versions(identifier)
        folders = @shelf.list(identifier.folder).select { it["type"] == "dir" }.map { it.fetch("name") }
        folders.grep(VERSION).map { Version.parse(it) }
      end

      def manifests(identifier, version)
        @shelf.texts(@shelf.list("#{identifier.folder}/#{version}").map { it.fetch("path") }.grep(/\.yaml\z/))
      end
    end
  end
end
