# frozen_string_literal: true

require_relative "../github/published_files"
require_relative "../newest_gems"
require_relative "refusal"

module Cutter
  module CommandLine
    class PublicRepository
      GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/reference/rubygems.md#trusted-publisher"

      def initialize(connection, project)
        @connection = connection
        @project = project
        @name = nil
      end

      def name = @name ||= (open_to_all || raise(Refusal, hidden)).fetch("full_name")

      def files = GitHub::PublishedFiles.new(@connection, name)

      def gems
        found = NewestGems.new(releases, @project.packages).to_a
        return found if found.any?

        raise Refusal, "no newest release of #{name} on GitHub has a gem; run this again after the first one that does"
      end

      private

      def releases = @connection.list("repos/#{name}/releases?per_page=100")

      def open_to_all
        # The login of the person's gh may show them a private one.
        found = @connection.request("GET", "repos/#{@project.name}").found_json
        found unless found&.fetch("private", false)
      end

      def hidden
        "GitHub has no public repository #{@project.name}, and cutter sets up no private one; #{GUIDE} has the steps " \
          "for that"
      end
    end
  end
end
