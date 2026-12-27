# frozen_string_literal: true

require_relative "cut_tagged"
require_relative "tagged"

module Cutter
  class UnmadeTag < Tagged
    def made? = false

    def built_as(commit) = commit == self.commit ? self : CutTagged.new(tag, commit)
  end
end
