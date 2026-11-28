# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class AnnotatedTag < TagCheck
    def problem
      "#{tag} is a lightweight tag; push an annotated tag (git tag -a)" unless github.annotated_tag?(tag.to_s)
    end
  end
end
