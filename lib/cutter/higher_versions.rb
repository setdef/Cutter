# frozen_string_literal: true

module Cutter
  class HigherVersions
    def initialize(before)
      @before = before
    end

    # Every version Cutter reads.
    ALL = new(nil)

    def include?(version)
      return false unless version

      before = @before
      before ? version > before : true
    end
  end
end
