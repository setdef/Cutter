# frozen_string_literal: true

require_relative "declared_files"
require_relative "found_files"
require_relative "tag"

module Cutter
  class Project
    def initialize(changelog, version_files = nil)
      @changelog = changelog
      # A project that declares no files has those of the kinds Cutter
      # ships found in its folder.
      @version_files = version_files ? DeclaredFiles.new(version_files) : FoundFiles.new(folder)
    end

    # @dynamic changelog, version_files
    attr_reader :changelog, :version_files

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

    def folder = ""
  end
end
