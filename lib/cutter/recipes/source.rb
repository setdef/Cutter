# frozen_string_literal: true

require_relative "address"
require_relative "../unpublishable"

module Cutter
  module Recipes
    class Source
      def self.of(url, hash, unpaired)
        address = Address.read(url.text)
        new(address, url, hash, unpaired) if address
      end

      def initialize(address, url, hash, unpaired)
        @address = address
        @url = url
        @hash = hash
        @unpaired = unpaired
      end

      def version = @address.version

      def of?(release) = release.owns?(@address)

      def edits(release)
        hash = @hash or raise Unpublishable, "#{@url.text} #{@unpaired}"
        [@url.edit(@address.at(release)), hash.edit(@address.digest(release))]
      end
    end
  end
end
