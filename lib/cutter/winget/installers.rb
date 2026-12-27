# frozen_string_literal: true

require_relative "unready"
require_relative "windows_file"

module Cutter
  module WinGet
    class Installers
      ZIP = { "InstallerType" => "zip", "NestedInstallerType" => "portable" }.freeze
      # A setup program of Fledge's installs for the person who runs it.
      SETUP = { "InstallerType" => "nullsoft", "Scope" => "user" }.freeze

      def initialize(assets)
        @assets = assets
        @setups, @archives = assets.names.filter_map { WindowsFile.read(it) }.partition(&:setup?)
      end

      def to_h
        # A windowed app's setup program puts it in the Start menu, where its
        # archive doesn't.
        @setups.empty? ? fields(ZIP, @archives) : fields(SETUP, @setups)
      end

      private

      def fields(type, files)
        apps = files.map(&:app).uniq
        raise Unready, "the release has no app for Windows, by the names that Fledge gives its files" if apps.empty?
        raise Unready, "the release has more than one app for Windows: #{apps.join(', ')}" if apps.size > 1

        { **type, "Installers" => files.map { it.entry(@assets) } }
      end
    end
  end
end
