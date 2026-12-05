# frozen_string_literal: true

require "English"
require "fileutils"
require_relative "disk_file"
require_relative "refusal"

module Cutter
  module CommandLine
    class SettingsTarget
      def initialize(path, name)
        @path = path
        @name = name
      end

      # @dynamic name
      attr_reader :name

      def taken?
        # A symbolic link that points nowhere is a file someone made too.
        File.exist?(@path) || File.symlink?(@path)
      end

      def text = (DiskFile.new(@path, @name).text if File.file?(@path))

      def write(text)
        folder = File.dirname(@path)
        FileUtils.mkdir_p(folder)
        place(File.join(folder, ".#{File.basename(@path)}.#{Process.pid}-#{rand(36**8).to_s(36)}"), text)
      rescue SystemCallError
        raise Refusal.unwritable(@name, $ERROR_INFO)
      end

      private

      def place(scratch, text)
        # A file in the same folder, renamed over the settings file, so that
        # an interrupted run leaves the settings file whole or absent. EXCL
        # opens no file another program made, and BINARY writes each line
        # feed as it is, on Windows too.
        File.open(scratch, File::WRONLY | File::CREAT | File::EXCL | File::BINARY) { it.write(text) }
        File.rename(scratch, @path)
      ensure
        FileUtils.rm_f(scratch)
      end
    end
  end
end
