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
  TAR = StringIO.new("".b).tap do |tar|
    Gem::Package::TarWriter.new(tar) do |writer|
      writer.add_file_simple("ruby-x86_64_linux/bin/ruby", 0o755, PROGRAM.bytesize) { it.write(PROGRAM) }
    end
  end
  BYTES = Zlib.gzip(TAR.string).freeze
  DIGEST = Digest::SHA256.hexdigest(BYTES).freeze
end
