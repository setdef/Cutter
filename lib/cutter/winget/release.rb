# frozen_string_literal: true

require "time"
require_relative "../version"

module Cutter
  module WinGet
    class Release
      def self.read(listed, prefix)
        # A pre-release never goes to WinGet.
        tag = listed.fetch("tag_name")
        version = tag[/\A#{Regexp.escape(prefix)}v?(\d+\.\d+\.\d+)\z/, 1]
        new(tag, Version.parse(version), Time.iso8601(listed.fetch("published_at"))) if version
      end

      # @dynamic tag, version, published
      attr_reader :tag, :version, :published

      def initialize(tag, version, published)
        @tag = tag
        @version = version
        @published = published
      end
    end
  end
end
