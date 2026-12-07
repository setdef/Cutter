# frozen_string_literal: true

class StaleNote
  SENTENCE = /Not in v\d+\.\d+\.\d+[^:\n]*: \[[^\]\n]*\]\([^)\n]*\)\./
  VERSION = /v(\d+\.\d+\.\d+)/
  # In the order a page can hold it: the last line of a page, a line of its
  # own with the blank line after it, the start of a paragraph, and the end or
  # middle of one.
  PLACES = [
    /\r?\n^#{SENTENCE}[ \t]*\r?\n?\z/,
    /^#{SENTENCE}[ \t]*\r?\n(?:[ \t]*\r?\n)?/,
    /^#{SENTENCE}[ \t]+/,
    / #{SENTENCE}/
  ].freeze

  def drop_in(text, release) = PLACES.reduce(text) { |written, place| written.gsub(place) { drop_one(it, release) } }

  private

  def drop_one(found, release) = found.scan(VERSION).flatten.all? { release.newer_than?(it) } ? "" : found
end
