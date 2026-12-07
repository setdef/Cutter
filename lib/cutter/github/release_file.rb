# frozen_string_literal: true

require "digest"

module Cutter
  module GitHub
    class ReleaseFile
      # @dynamic name, url, digest
      attr_reader :name, :url, :digest

      def self.from(asset) = new(asset.fetch("name"), asset.fetch("url"), asset["digest"])

      def initialize(name, url, digest)
        @name = name
        @url = url
        @digest = digest
      end

      def gem? = name.end_with?(".gem")

      def holds?(bytes) = digest == "sha256:#{Digest::SHA256.hexdigest(bytes)}"
    end
  end
end
