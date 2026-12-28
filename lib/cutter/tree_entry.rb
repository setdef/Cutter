# frozen_string_literal: true

module Cutter
  class TreeEntry
    # The mode git gives a symbolic link.
    LINK = "120000"

    def initialize(mode, type, sha)
      @mode = mode
      @type = type
      @sha = sha
    end

    # @dynamic sha
    attr_reader :sha

    def blob? = @type == "blob"

    def file? = blob? && @mode != LINK

    def folder? = @type == "tree"

    def kind = [@mode, @type]

    def key = [@mode, @type, @sha]
  end
end
