# frozen_string_literal: true

module Widgets
  # The upstream API pages by three.
  PAGE = 3

  class Widget
    LIMIT = 4 # a trailing comment
    def size = 1

    def color
      # The upstream API returns red by default.
      :red
    end

    # SPDX-SnippetBegin
    # SPDX-License-Identifier: MIT
    # SPDX-SnippetCopyrightText: 2020 Example
    # SPDX-SnippetComment: Ported from example's widget.rb
    def ported = 2
    # SPDX-SnippetEnd

    # A comment with a blank line below it.

    def spaced = 3
  end
end
