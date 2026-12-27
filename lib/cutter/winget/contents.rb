# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "unready"

module Cutter
  module WinGet
    class Contents
      # What the makers of setup programs leave in each, by WinGet's name for
      # its kind.
      SETUPS = { "nullsoft" => "NullsoftInst", "inno" => "Inno Setup" }.freeze

      def initialize(files, tar)
        @files = files
        @tar = tar
      end

      def setup(file)
        bytes = read(file)
        SETUPS.keys.find { bytes.include?(SETUPS.fetch(it)) } ||
          raise(Unready, "#{file.name} is a setup program of neither NSIS nor Inno Setup")
      end

      def program(file)
        found = names(file).grep(/\.exe\z/i)
        # An app's archive may hold more programs than the app, such as the
        # Ruby that it runs on.
        named = found.select { file.name.downcase.start_with?(File.basename(it, ".*").downcase) }
        sole(named) || sole(found) || raise(Unready, "Cutter can't tell which program in #{file.name} is the app: " \
                                                     "#{found.empty? ? 'it has none' : found.join(', ')}")
      end

      private

      def names(file)
        out, status = Dir.mktmpdir do |folder|
          path = File.join(folder, "archive.zip")
          File.binwrite(path, read(file))
          # Ruby's standard library reads no zip, and Windows' tar does.
          Open3.capture2e(*@tar, "-tf", path)
        end
        status.success? ? out.scrub.lines(chomp: true) : raise(Unready, "#{file.name} is no archive that opens")
      end

      def read(file)
        bytes = @files.bytes(file)
        file.holds?(bytes) ? bytes : raise(Unready, "#{file.name} differs from GitHub's digest of it")
      end

      def sole(programs) = (programs.first if programs.one?)
    end
  end
end
