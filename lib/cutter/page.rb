# frozen_string_literal: true

module Cutter
  class Page
    # @dynamic title, notes
    attr_reader :title, :notes

    def initialize(title, notes)
      @title = title
      @notes = notes
    end
  end
end
