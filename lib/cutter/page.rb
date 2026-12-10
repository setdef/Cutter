# frozen_string_literal: true

module Cutter
  class Page
    # @dynamic title, notes
    attr_reader :title, :notes

    def initialize(title, notes, tag)
      @title = title
      @notes = notes
      @tag = tag
    end

    def prerelease? = @tag.prerelease?
  end
end
