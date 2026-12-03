# frozen_string_literal: true

require_relative "example_page"
require_relative "pinned_release"

class ExamplePins
  PAGES = ["README.md", "docs/**/*.md"].freeze

  def initialize(root)
    @root = File.realpath(root)
  end

  def raise_to(version, commit)
    release = PinnedRelease.new(version, commit)
    pages.filter_map { it.raise_to(release) }
  end

  private

  def pages
    names = PAGES.flat_map { |pattern| Dir.glob(pattern, base: @root) }
    names.map { ExamplePage.new(@root, it) }.select(&:readable?)
  end
end
