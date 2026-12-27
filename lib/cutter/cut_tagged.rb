# frozen_string_literal: true

require_relative "tagged"

module Cutter
  class CutTagged < Tagged
    def made? = false

    def recorded?
      # The branch lacks the version of a commit that no branch holds, a
      # pre-release's too, and the record step brings it.
      true
    end
  end
end
