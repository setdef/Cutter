# frozen_string_literal: true

require_relative "../release_tag"

module Cutter
  module Recipes
    class PublishedTag
      # A tag after its package's prefix.
      UNPREFIXED = /\Av?#{ReleaseTag::VERSION}\z/

      def initialize(prefix, name)
        @prefix = prefix
        @name = name
        @version = ReleaseTag.version(name)
      end

      # @dynamic version
      attr_reader :version

      def to_s = @name

      def package? = !@prefix.empty?

      def earlier(names)
        same = names.select { like?(it) }.map { PublishedTag.new(@prefix, it) }
        same.select { it.version < version }
      end

      def like?(name) = name.start_with?(@prefix) && UNPREFIXED.match?(name.delete_prefix(@prefix))
    end
  end
end
