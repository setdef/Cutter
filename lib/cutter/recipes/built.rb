# frozen_string_literal: true

require "digest"
require_relative "../github/release_file"
require_relative "../release_tag"
require_relative "published_tag"
require_relative "release"

module Cutter
  module Recipes
    class Built
      # The version of a build whose files don't say it. It only fills the
      # addresses of recipes that nobody will see.
      UNSAID = "1.0.0"

      def self.digest(path) = "#{Release::SHA256}#{Digest::SHA256.file(path).hexdigest}"

      def self.file(path) = GitHub::ReleaseFile.new(File.basename(path), path, digest(path))

      def initialize(project, folder)
        @project = project
        @folder = folder
      end

      def releases(prefixes)
        packages(prefixes).map { |prefix, paths| release(prefix, paths) }
      end

      private

      def packages(prefixes)
        # A file goes to the package with the longest tag prefix that its path
        # starts with, as in a release.
        longest = prefixes.sort_by { -it.length }
        @folder.paths.group_by { |path| longest.find { path.start_with?(it) }.to_s }
      end

      def release(prefix, paths)
        files = paths.map { Built.file(@folder.path_of(it)) }
        version = files.filter_map { it.name[ReleaseTag::VERSION] }.first || UNSAID
        Release.new(@project, PublishedTag.new(prefix, "#{prefix}v#{version}"), files)
      end
    end
  end
end
