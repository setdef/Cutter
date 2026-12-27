# frozen_string_literal: true

require_relative "past"

module Cutter
  module WinGet
    class Package
      def initialize(identifier, catalog)
        @identifier = identifier
        @catalog = catalog
      end

      def versions = @versions ||= @catalog.versions(@identifier)

      def last = versions.max&.then { Past.new(it, @catalog.manifests(@identifier, it)) }
    end
  end
end
