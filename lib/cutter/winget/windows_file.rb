# frozen_string_literal: true

module Cutter
  module WinGet
    class WindowsFile
      # The names that `fledge build` gives its files for Windows.
      FORM = /\A(?<folder>(?<app>.+)-(?<processor>x64|aarch64)-mingw-ucrt)(?<kind>\.zip|-setup\.exe)\z/
      ARCHITECTURES = { "x64" => "x64", "aarch64" => "arm64" }.freeze

      def self.read(name)
        match = FORM.match(name)
        new(name, match.named_captures.transform_values(&:to_s)) if match
      end

      def initialize(name, words)
        @name = name
        @words = words
      end

      def app = @words.fetch("app")

      def setup? = @words.fetch("kind") == "-setup.exe"

      def entry(assets)
        address, hash = assets.entry(@name)
        { "Architecture" => ARCHITECTURES.fetch(@words.fetch("processor")),
          "InstallerUrl" => address, "InstallerSha256" => hash, **program }
      end

      private

      def program
        return {} if setup?

        { "NestedInstallerFiles" => [{ "RelativeFilePath" => "#{@words.fetch('folder')}\\#{app}.exe",
                                       "PortableCommandAlias" => app }] }
      end
    end
  end
end
