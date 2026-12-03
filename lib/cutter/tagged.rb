# frozen_string_literal: true

module Cutter
  class Tagged
    # @dynamic tag, commit
    attr_reader :tag, :commit

    def initialize(tag, commit)
      @tag = tag
      @commit = commit
    end

    def version = @tag.version

    def outputs = { commit: @commit, version:, tag: @tag }

    def handed = { "record-tag": @tag, "record-commit": @commit }
  end
end
