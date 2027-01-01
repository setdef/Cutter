# frozen_string_literal: true

require_relative "missing_platforms"

module Cutter
  class PlatformGemsFirst
    def initialize(platforms, for_ruby)
      @platforms = platforms
      @for_ruby = for_ruby
    end

    def push(files, registry)
      failed = @platforms.transform_values { it.push(files, registry) }.compact
      failed.values + last(MissingPlatforms.new(failed), files, registry)
    end

    private

    def last(missing, files, registry)
      return @for_ruby.values.filter_map { it.push(files, registry) } if missing.none?

      @for_ruby.keys.map { missing.hold(it) }
    end
  end
end
