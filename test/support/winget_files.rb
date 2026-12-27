# frozen_string_literal: true

require "digest"
require "rbconfig"
require "cutter/github/release_file"
require "cutter/winget/assets"
require "cutter/winget/contents"

module WinGetFiles
  # A stand-in for Windows' tar: the "archives" of these tests are lists of
  # the names in them.
  TAR = [RbConfig.ruby, "-e", "text = File.read(ARGV.last); abort if text.empty?; puts text", "--"].freeze
  BYTES = "invoice/ruby.exe\ninvoice/invoice.exe\n"
  DIGEST = Digest::SHA256.hexdigest(BYTES)

  def self.assets(*names, tag: "v0.4.0", digest: "sha256:#{'ab' * 32}")
    Cutter::WinGet::Assets.new("acme/invoice", tag, names.map { Cutter::GitHub::ReleaseFile.new(it, "", digest) })
  end

  def self.whole(names, bytes = BYTES) = assets(*names, digest: "sha256:#{Digest::SHA256.hexdigest(bytes)}")

  def self.contents(bytes = BYTES)
    Cutter::WinGet::Contents.new(Struct.new(:text) do
      def bytes(_)
        text
      end
    end.new(bytes), TAR)
  end
end
