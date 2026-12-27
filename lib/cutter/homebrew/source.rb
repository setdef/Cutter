# frozen_string_literal: true

require_relative "../recipes/address"
require_relative "../unpublishable"

module Cutter
  module Homebrew
    class Source
      def self.of(url, hash)
        address = Recipes::Address.read(url.text)
        new(address, url, hash) if address
      end

      def initialize(address, url, hash)
        @address = address
        @url = url
        @hash = hash
      end

      def version = @address.version

      def of?(release) = release.owns?(@address)

      def edits(release)
        hash = @hash or raise Unpublishable, "#{@url.text} has no sha256 after it"
        [@url.edit(@address.at(release)), hash.edit(@address.digest(release))]
      end
    end
  end
end
