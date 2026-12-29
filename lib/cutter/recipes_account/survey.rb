# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "../github/release_file"
require_relative "../newest_releases"
require_relative "../recipes/project"
require_relative "../recipes/published_tag"
require_relative "../recipes/release"
require_relative "owner"

module Cutter
  module RecipesAccount
    class Survey
      def initialize(connection, project)
        @connection = connection
        @project = project
      end

      def about(repository) = @connection.request("GET", "repos/#{repository}").found_json

      def said
        @said ||= open_to_all || raise(CommandLine::Refusal, "GitHub has no public repository #{@project.name}. A " \
                                                             "package manager downloads files with no login, so it " \
                                                             "can install nothing of a private one")
      end

      def name = said.fetch("full_name")

      def installations = Owner.new(said["owner"].to_h).installations

      def project = Recipes::Project.new(said)

      def jobs(workflow) = @project.jobs(workflow)

      def newest
        # A package that nobody has released yet gets its first recipe from
        # the job.
        listed = NewestReleases.new(releases)
        @project.packages.filter_map { |package| listed.of(package)&.then { release(package.line_prefix, it) } }
      end

      private

      def open_to_all = about(@project.name)&.then { it unless it["private"] }

      def releases = @connection.list("repos/#{name}/releases?per_page=100")

      def release(prefix, found)
        files = found.fetch("assets").map { GitHub::ReleaseFile.from(it) }
        Recipes::Release.new(name, Recipes::PublishedTag.new(prefix, found.fetch("tag_name")), files)
      end
    end
  end
end
