# frozen_string_literal: true

require "digest"
require "rubygems/package"
require "stringio"
require "zlib"

module RubyArchive
  # A stand-in for an archive of outfit-rb/builds: a folder named for its
  # platform, with a program that prints a version as ruby does. The tests
  # share one, since a tar holds the time it was made, so each has a digest of
  # its own.
  PROGRAM = "#!/bin/sh\necho 'ruby 4.1.0'\n"

  def self.holding(path)
    tar = StringIO.new("".b)
    Gem::Package::TarWriter.new(tar) do |writer|
      writer.add_file_simple(path, 0o755, PROGRAM.bytesize) { it.write(PROGRAM) }
    end
    Zlib.gzip(tar.string)
  end

  BYTES = holding("ruby-x86_64_linux/bin/ruby").freeze
  DIGEST = Digest::SHA256.hexdigest(BYTES).freeze
end
