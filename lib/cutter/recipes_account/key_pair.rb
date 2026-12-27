# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../unpublishable"

module Cutter
  module RecipesAccount
    module KeyPair
      def self.make(title)
        # Dir.mktmpdir makes a folder that only its owner can open, and takes
        # it away again, whatever ends the block.
        Dir.mktmpdir("cutter-key") do |folder|
          path = File.join(folder, "key")
          generate(title, path)
          yield File.read("#{path}.pub").strip, File.read(path)
        end
      end

      def self.generate(title, path)
        out, status = Open3.capture2e("ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-C", title, "-f", path)
        raise Unpublishable, "ssh-keygen made no key: #{out.strip}" unless status.success?
      rescue Errno::ENOENT
        raise Unpublishable, "found no ssh-keygen, which comes with OpenSSH and makes the key"
      end
    end
  end
end
