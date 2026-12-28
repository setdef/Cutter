# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "../newest_releases"
require_relative "../recipes_account/gh"
require_relative "../unpublishable"

module Cutter
  module NpmAccount
    class ReleaseRuns
      # The runs that made a repository's releases.
      NONE = "GitHub has no release of %s yet, and npm trusts a workflow only for a package that it has; release a " \
             "version, then run this again"
      # What Cutter's commit says of the run that made it.
      RUN = %r{/actions/runs/(\d+) made this commit\.}
      GONE = "can't get the artifact %<artifact>s of the run that released %<tag>s, which GitHub keeps for 90 days " \
             "unless you say otherwise: %<said>s"

      def initialize(hub, repository, artifact)
        @gh = hub
        @repository = repository
        @artifact = artifact
        @runs = {}
      end

      # @dynamic artifact
      attr_reader :artifact

      def newest(projects)
        newest = tagged(projects)
        newest.empty? ? raise(CommandLine::Refusal, format(NONE, @repository)) : newest
      end

      def of(tag) = @runs[tag] ||= stated(tag) || pushed(tag)

      def download(tag, folder)
        words = ["run", "download", of(tag), "--repo", @repository, "--name", @artifact, "--dir", folder]
        said = @gh.run(words, limit: RecipesAccount::Gh::DOWNLOAD)
        raise Unpublishable, format(GONE, artifact: @artifact, tag:, said: said.reason) unless said.done?
      end

      private

      def tagged(projects)
        listed = NewestReleases.new(asked("releases?per_page=100"))
        projects.filter_map { |project| listed.of(project)&.then { [project, it.fetch("tag_name")] } }
      end

      def asked(path) = @gh.api("GET", "repos/#{@repository}/#{path}").json

      def stated(tag) = asked("commits/#{tag}").fetch("commit").fetch("message")[RUN, 1]

      def pushed(tag)
        # A person's tag of 1.0.0 has a run of its own.
        run = asked("actions/runs?event=push&branch=#{tag}").fetch("workflow_runs").first
        run ? run.fetch("id").to_s : raise(Unpublishable, "GitHub shows no run that released #{tag}")
      end
    end
  end
end
