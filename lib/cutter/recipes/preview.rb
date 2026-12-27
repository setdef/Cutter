# frozen_string_literal: true

require "digest"
require "English"
require_relative "../git"
require_relative "../github/error"
require_relative "../github/release_file"
require_relative "../release_tag"
require_relative "../unpublishable"
require_relative "published_tag"
require_relative "release"

module Cutter
  module Recipes
    class Preview
      NOTHING = "The artifact holds no file that a program is installed from."
      # The version of a build whose files don't say it. It only fills the
      # addresses of recipes that nobody will see.
      UNSAID = "1.0.0"

      def self.release(project, folder)
        files = folder.assets.map { |name, path| GitHub::ReleaseFile.new(name, path, digest(path)) }
        version = files.filter_map { it.name[ReleaseTag::VERSION] }.first || UNSAID
        Release.new(project, PublishedTag.new("", "v#{version}"), files)
      end

      def self.digest(path) = "#{Release::SHA256}#{Digest::SHA256.file(path).hexdigest}"

      def initialize(place, step)
        @place = place
        @step = step
      end

      def show(project, folder)
        lines = @place.previewed(Preview.release(project, folder))
        @step.summarize(lines.empty? ? NOTHING : lines.join("\n"))
      rescue GitHub::Error, GitFailure, Unpublishable
        # Nobody asked for a release, so what stops the preview is no failure.
        @step.note("Cutter can't tell what it would publish to #{@place}: #{$ERROR_INFO}")
      end
    end
  end
end
