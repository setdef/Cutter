# frozen_string_literal: true

module Cutter
  module Npm
    class Trusted
      # What npm calls the right to publish a version directly, where one
      # that is staged waits for a person's approval.
      PUBLISH = "createPackage"

      def initialize(stated)
        @stated = stated
      end

      def id = @stated["id"].to_s

      def for?(claims)
        @stated.values_at("type", "repository", "file", "environment").map(&:to_s) == ["github", *claims]
      end

      def publishes? = Array(@stated["permissions"]).include?(PUBLISH)

      def kept_by?(ids) = publishes? && ids.include?(id)
    end
  end
end
