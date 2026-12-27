# frozen_string_literal: true

require "digest"
require "English"
require "rubygems/package"
require "zlib"
require_relative "manifest"
require_relative "unreadable"

module Cutter
  module Npm
    class Tarball
      # npm takes a package's files from the one folder they are in, whatever
      # its name.
      MANIFEST = %r{\A[^/]+/package\.json\z}

      def self.stated(entries)
        entry = entries.find { MANIFEST.match?(it.full_name) } or raise Unreadable, "holds no package.json"
        entry.read.to_s
      end

      def initialize(path)
        @path = path
      end

      # @dynamic path
      attr_reader :path

      def manifest
        Manifest.read(stated)
      rescue Unreadable
        raise Unreadable, "#{File.basename(@path)} #{$ERROR_INFO}"
      end

      def integrity = "sha512-#{Digest::SHA512.file(@path).base64digest}"

      private

      def stated
        File.open(@path, "rb") { Tarball.stated(Gem::Package::TarReader.new(Zlib::GzipReader.new(it))) }
      rescue Zlib::Error, Gem::Package::Error, ArgumentError
        raise Unreadable, "is no gzipped tar"
      end
    end
  end
end
