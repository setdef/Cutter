# frozen_string_literal: true

require_relative "issues/literal"

module Cutter
  class LateDoubt
    def self.of(preview)
      path = preview.project.changelog
      preview.news.doubted.map { new(path, it) }
    end

    def initialize(path, late)
      @path = path
      @late = late
    end

    def section = "#{@late.place} in #{Issues::Literal.new(@path).span}"

    def to_s = @late.unlisted(@path)
  end
end
