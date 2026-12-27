# frozen_string_literal: true

require_relative "../version_spelling"

module Cutter
  module Npm
    class Listed
      def initialize(document)
        @document = document
      end

      def there? = !@document.empty?

      def holds?(package) = @document.dig("dist", "integrity") == package.integrity

      def above?(version) = releases.any? { it > version }

      private

      def releases
        # A pre-release, such as the placeholder, or a version that Cutter
        # never releases, gives way to any release.
        [VersionSpelling::SEMVER.read(@document["version"].to_s)].compact.reject(&:prerelease?)
      end
    end
  end
end
