# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class UnreleasedTag < TagCheck
    def problem
      "GitHub has a release #{tag} already" if github.release?(tag.to_s)
    end
  end
end
