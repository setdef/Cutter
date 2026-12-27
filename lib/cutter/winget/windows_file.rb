# frozen_string_literal: true

module Cutter
  module WinGet
    class WindowsFile
      # The words for a processor that projects put into their files' names,
      # by WinGet's name for it.
      PROCESSORS = { "x64" => /(?<![a-z0-9])(?:x64|x86[_-]64|amd64|win64)(?![a-z0-9])/i,
                     "arm64" => /(?<![a-z0-9])(?:arm64|aarch64)(?![a-z0-9])/i }.freeze
      # An archive says that it is for Windows. A setup program needn't.
      FORM = /(?:(?<![a-z])(?:win(?:dows|32|64)?|mingw|msvc)(?![a-z]).*\.zip|(?:setup|install).*\.exe)\z/i

      def self.of(files) = files.map { new(it) }.select(&:usable?)

      def self.unclear(files) = files.map(&:name).grep(FORM)

      def self.archive(program)
        { "InstallerType" => "zip", "NestedInstallerType" => "portable",
          "NestedInstallerFiles" => [{ "RelativeFilePath" => program.tr("/", "\\"),
                                       "PortableCommandAlias" => File.basename(program, ".*") }] }
      end

      def initialize(file)
        @file = file
      end

      def name = @file.name

      def processor = PROCESSORS.keys.find { PROCESSORS.fetch(it).match?(name) }

      def usable? = processor ? FORM.match?(name) : false

      def setup? = name.downcase.end_with?(".exe")

      def fields(contents)
        setup? ? { "InstallerType" => contents.setup(@file) } : WindowsFile.archive(contents.program(@file))
      end
    end
  end
end
