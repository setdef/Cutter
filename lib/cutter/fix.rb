# frozen_string_literal: true

module Cutter
  class Fix
    # The kind of fix each heading a fix adds entries under makes it.
    KINDS = { "Fixed" => :fixed, "Security" => :security }.freeze

    def initialize(sha, changes)
      @sha = sha
      @changes = changes
    end

    # @dynamic sha, changes
    attr_reader :sha, :changes

    def kinds = @changes.map { KINDS.fetch(it.heading) }.uniq
  end
end
