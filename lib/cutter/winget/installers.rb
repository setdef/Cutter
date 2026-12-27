# frozen_string_literal: true

require_relative "unready"
require_relative "windows_file"

module Cutter
  module WinGet
    class Installers
      NONE = "has no .zip or setup program for Windows whose name states x64 or arm64"

      def initialize(assets, contents)
        @assets = assets
        @contents = contents
      end

      def to_a
        found = files.group_by(&:processor)
        raise Unready, "the release #{NONE}" if found.empty?

        found.map { |processor, files| entry(processor, files) }
      end

      private

      def files
        # An app's setup program puts it in the Start menu, where its archive
        # doesn't.
        setups, archives = WindowsFile.of(@assets.files).partition(&:setup?)
        setups.empty? ? archives : setups
      end

      def entry(processor, files)
        raise Unready, "the release has more than one app for #{processor}: #{files.map(&:name).join(', ')}" if
          files.size > 1

        files.reduce({ "Architecture" => processor }) do |found, file|
          found.merge(listed(file.name), file.fields(@contents))
        end
      end

      def listed(name)
        address, hash = @assets.entry(name)
        { "InstallerUrl" => address, "InstallerSha256" => hash }
      end
    end
  end
end
