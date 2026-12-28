# frozen_string_literal: true

require "time"
require_relative "changelog"

module Cutter
  class ReleaseSection
    HEADING = /\A## \[(?<version>[^\]]+)\] - (?<date>\d{4}-\d\d-\d\d)\s*\z/

    def initialize(text, version)
      @text = text
      @version = version.to_s
      @changelog = Changelog.new(text)
    end

    def there? = @changelog.released?(@version)

    def changes = @changelog.dated(@version)

    def date
      # A person may write a heading without a date.
      found = @text.lines(chomp: true).filter_map { HEADING.match(it) }.find { it[:version] == @version }
      Time.iso8601("#{found[:date]}T00:00:00Z") if found
    end
  end
end
