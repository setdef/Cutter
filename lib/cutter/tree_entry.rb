# frozen_string_literal: true

module Cutter
  class TreeEntry
    def initialize(mode, type, sha)
      @mode = mode
      @type = type
      @sha = sha
    end

    # @dynamic sha
    attr_reader :sha

    def blob? = @type == "blob"

    def folder? = @type == "tree"

    def kind = [@mode, @type]

    def key = [@mode, @type, @sha]
  end
end
