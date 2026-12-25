# frozen_string_literal: true

module Cutter
  class Page
    # @dynamic title, notes
    attr_reader :title, :notes

    def initialize(title, notes, tag, latest)
      @title = title
      @notes = notes
      @tag = tag
      @latest = latest
    end

    def prerelease? = @tag.prerelease?

    def latest? = @latest
  end
end
