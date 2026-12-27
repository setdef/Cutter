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
        names = files.map(&:name)
        raise Unready, "the release has more than one app for #{processor}: #{names.join(', ')}" if names.size > 1

        address, hash = names.flat_map { @assets.entry(it) }
        { "Architecture" => processor, "InstallerUrl" => address, "InstallerSha256" => hash,
          **files.map { it.fields(@contents) }.reduce({}, :merge) }
      end
    end
  end
end
