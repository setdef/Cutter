# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "archive"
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
        out, status = listed(read(file))
        name = file.name
        raise Unready, "#{name} is no archive that opens" unless status.success?

        Archive.new(name, out.scrub.lines(chomp: true)).program
      end

      private

      def listed(bytes)
        # Ruby's standard library reads no zip, and Windows' tar does.
        Dir.mktmpdir do |folder|
          path = File.join(folder, "archive.zip")
          File.binwrite(path, bytes)
          Open3.capture2e(*@tar, "-tf", path)
        end
      end

      def read(file)
        bytes = @files.bytes(file)
        file.holds?(bytes) ? bytes : raise(Unready, "#{file.name} differs from GitHub's digest of it")
      end
    end
  end
end
