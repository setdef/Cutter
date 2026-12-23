# frozen_string_literal: true

require_relative "changes"

module Cutter
  class NoChangelog
    def initialize
      @changes = Changes.new([])
    end

    def problem = "does not exist; set the changelog input to your changelog's path"

    def released?(_version) = false

    def versions = []

    def dated(_version) = changes

    # @dynamic changes
    attr_reader :changes
  end
end
