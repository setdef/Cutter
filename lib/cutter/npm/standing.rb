# frozen_string_literal: true

require_relative "dist_tag"

module Cutter
  module Npm
    class Standing
      def initialize(package, registry)
        @package = package
        @registry = registry
      end

      def listed = @registry.find(@package.name, @package.version)

      def there? = listed.there?

      def taken? = listed.holds?(@package)

      def known? = latest.there?

      def dist_tag(version) = DistTag.of(version, latest)

      def lacking(built)
        version = @package.version
        (@package.needs - built).reject { @registry.find(it, version).there? }.map do |other|
          "#{@package} needs #{other} #{version}, which neither the artifact nor npm has: build it in the same run"
        end
      end

      private

      def latest = @registry.find(@package.name, "latest")
    end
  end
end
