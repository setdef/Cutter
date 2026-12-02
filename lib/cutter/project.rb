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

    def tag_of(version) = tag("#{prefix}v#{version}")

    def name = nil

    def variables = { "CUTTER_CHANGELOG" => changelog }

    private

    def prefix = ""
  end
end
