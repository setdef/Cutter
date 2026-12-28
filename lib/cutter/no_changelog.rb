# frozen_string_literal: true

require_relative "changes"

module Cutter
  class NoChangelog
    def initialize
      @changes = Changes.new([])
    end

    def problem
      "does not exist; give your changelog's path in .config/cutter.yml, as the changelog setting, " \
        "or for a package as its changelog under packages"
    end

    def released?(_version) = false

    def versions = []

    def dated(_version) = changes

    # @dynamic changes
    attr_reader :changes
  end
end
