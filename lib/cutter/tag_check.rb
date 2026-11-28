# frozen_string_literal: true

module Cutter
  class TagCheck
    def initialize(github, tag)
      @github = github
      @tag = tag
    end

    private

    # @dynamic github, tag
    attr_reader :github, :tag
  end
end
