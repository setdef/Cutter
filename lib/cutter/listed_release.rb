# frozen_string_literal: true

require_relative "gem_release"
require_relative "github/release_file"
require_relative "released_gem"
require_relative "version_spelling"

module Cutter
  class ListedRelease
    # A gem's name, as RubyGems allows one.
    NAME = /[A-Za-z0-9._-]+?/

    def initialize(release)
      @assets = release.fetch("assets")
      @version = GemRelease.version(release.fetch("tag_name"))
    end

    def gems
      version = @version or return []
      named(version).map do |name, assets|
        ReleasedGem.new(name, version, assets.map { GitHub::ReleaseFile.from(it) })
      end
    end

    private

    def named(version)
      # `gem build` names a file for the gem's name, its version, and, for a
      # gem of one platform, the platform.
      spelled = VersionSpelling::RUBYGEMS.spelled(version)
      file = /\A(#{NAME})-#{Regexp.escape(spelled)}(?:-[^-].*)?\.gem\z/
      @assets.group_by { it.fetch("name")[file, 1] }.except(nil)
    end
  end
end
