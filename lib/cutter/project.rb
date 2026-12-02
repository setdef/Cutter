# frozen_string_literal: true

require_relative "tag"

module Cutter
  class Project
    def initialize(changelog)
      @changelog = changelog
    end

    # @dynamic changelog
    attr_reader :changelog

    def tag(name) = Tag.new(name, prefix)

    def name = nil

    private

    def prefix = ""
  end
end
