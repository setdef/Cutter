# frozen_string_literal: true

class DocPlacement
  class CommentBlock
    # The tags CONTRIBUTING.md has ported code carry between snippet comments.
    SPDX_SNIPPET_TAG = /\A#\s*SPDX-(?:SnippetBegin|SnippetEnd|License-Identifier|SnippetCopyrightText|SnippetComment)\b/

    def initialize(comments)
      @comments = comments
    end

    def documentation? = @comments.any? && !@comments.all?(SPDX_SNIPPET_TAG)
  end
end
