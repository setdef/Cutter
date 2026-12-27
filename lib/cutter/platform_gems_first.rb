# frozen_string_literal: true

require_relative "prose"

module Cutter
  class PlatformGemsFirst
    def initialize(platforms, for_ruby)
      @platforms = platforms
      @for_ruby = for_ruby
    end

    def push(files, registry)
      failed = @platforms.transform_values { it.push(files, registry) }.compact
      failed.values + last(failed.keys, files, registry)
    end

    private

    def last(missing, files, registry)
      return @for_ruby.values.filter_map { it.push(files, registry) } if missing.empty?

      @for_ruby.keys.map do |name|
        "Cutter didn't push #{name}, which RubyGems would install on a computer whose platform's gem is missing. " \
          "It goes up once RubyGems.org has #{Prose.list(missing)}."
      end
    end
  end
end
