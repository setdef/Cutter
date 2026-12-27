# frozen_string_literal: true

module Cutter
  class VersionInName
    # What a longer number has before a version in it, as 4.1.2.0 has before
    # 1.2.0. The digits that end a word, as in win64 or x86_64, are no number.
    LONGER = /(?:(?<![A-Za-z\d])(?<!x86_)v?\d+\.)?/

    def initialize(version)
      @version = version.to_s
      # Also no number goes on after it, where .7z is a kind of file.
      @form = /#{LONGER}(?<!\d)#{Regexp.escape(@version)}(?!\d|\.\d+(?![A-Za-z\d]))/
    end

    def in?(name) = name.scan(@form).include?(@version)

    def replaced(name, other) = name.gsub(@form) { it == @version ? other : it }
  end
end
