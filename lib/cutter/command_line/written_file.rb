# frozen_string_literal: true

require "English"
require "fileutils"
require_relative "../checkout_file"
require_relative "refusal"

module Cutter
  module CommandLine
    class WrittenFile
      def initialize(root, name, text)
        @root = root
        @name = name
        @text = text
      end

      # @dynamic name, text
      attr_reader :name, :text

      def shown = "#{@name}:\n\n#{@text.gsub(/^(?=.)/, '  ')}\n"

      def there?
        # A symbolic link could take the file outside the repository, and one
        # that points nowhere is a file that someone made too.
        folder = File.dirname(@name)
        raise Refusal, "can't write #{@name}: #{folder} is a symbolic link, or is in one" if
          CheckoutFile.new(@root, folder).linked?

        File.exist?(path) || File.symlink?(path)
      end

      def write
        folder = File.dirname(path)
        FileUtils.mkdir_p(folder)
        place(File.join(folder, ".#{File.basename(path)}.#{Process.pid}-#{rand(36**8).to_s(36)}"))
      rescue SystemCallError
        raise Refusal.unwritable(@name, $ERROR_INFO)
      end

      private

      def path = File.join(@root, @name)

      def place(scratch)
        # A file in the same folder, renamed into place, so that an
        # interrupted run leaves the file whole or absent. EXCL opens no file
        # that another program made, and BINARY writes each line feed as it
        # is, on Windows too.
        File.open(scratch, File::WRONLY | File::CREAT | File::EXCL | File::BINARY) { it.write(@text) }
        File.rename(scratch, path)
      ensure
        FileUtils.rm_f(scratch)
      end
    end
  end
end
