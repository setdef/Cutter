# frozen_string_literal: true

require_relative "listed_files"
require_relative "unready"

module Cutter
  module WinGet
    class Revision
      # What people read of one version alone, with the lines of its block.
      PAST = /^(?:ReleaseNotes|ReleaseDate):.*\n(?:(?:[ \t\r].*)?\n)*/
      VERSIONED = /^[ \t-]*(?:PackageVersion|ReleaseNotesUrl|RelativeFilePath|DisplayVersion):.*$/
      # These state more that is new in each version, such as a product code,
      # which only the installer shows.
      CLOSED = /^[ \t-]*(?:Nested)?InstallerType:[ \t]*["']?(msix|appx|msi|wix|burn)\b/

      def initialize(past, version, assets)
        # A request written anew for its version keeps that version's notes.
        @dated = past == version ? /(?!)/ : PAST
        @past = /(?<![\d.])#{Regexp.escape(past)}(?!\.?\d)/
        @version = version
        @assets = assets
      end

      def of(text)
        type = text[CLOSED, 1]
        raise Unready, "Cutter can't write the next manifest of an installer of the type #{type}" if type

        # The addresses come last, since the swap would leave them half new.
        ListedFiles.new(text.gsub(@dated, "").gsub(VERSIONED) { swapped(it) }).replaced do |address|
          @assets.entry(swapped(@assets.own(address)))
        end
      end

      private

      def swapped(text) = text.gsub(@past, @version)
    end
  end
end
