# frozen_string_literal: true

module Cutter
  class TagPrefix
    # A tag's name may hold these, and nothing in them changes the path of
    # a request to GitHub that the name goes into. A slash needs no encoding
    # there: releases/tags/ and git/ref/tags/ answer for a name with one
    # as they do for its percent-encoded form.
    FORM = %r{\A[\w@-][\w.@-]*(?:/[\w@-][\w.@-]*)*/?\z}

    def initialize(text)
      @text = text
    end

    def problem
      return "is not letters, digits, and . _ - @, in parts between slashes that don't start with a period" unless
        FORM.match?(@text)

      "has no letter or digit to title its releases with" if title.empty?
    end

    def title = @text.sub(/[^[:alnum:]]+\z/, "")
  end
end
