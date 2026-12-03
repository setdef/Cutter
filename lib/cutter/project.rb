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

    def line_prefix = prefix

    def line_version(branch)
      line = branch.delete_prefix(prefix)
      return unless branch.start_with?(prefix) && Version::RELEASE_BRANCH.match?(line)

      Version.parse("#{line.delete_prefix('release/')}.0")
    end

    private

    def prefix = ""
  end
end
