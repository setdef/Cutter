# frozen_string_literal: true

require_relative "past"

module Cutter
  module WinGet
    class Package
      def initialize(identifier, community)
        @identifier = identifier
        @community = community
      end

      def versions = @versions ||= @community.versions(@identifier)

      def last = versions.max&.then { Past.new(it, @community.manifests(@identifier, it)) }
    end
  end
end
