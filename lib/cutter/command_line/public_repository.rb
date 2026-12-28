# frozen_string_literal: true

require_relative "../github/connection"
require_relative "../github/published_files"
require_relative "../newest_gems"
require_relative "refusal"

module Cutter
  module CommandLine
    class PublicRepository
      GUIDE = "https://github.com/setdef/Cutter/blob/trunk/docs/how-to/push-gems.md#set-up-a-gem-on-the-website"

      def initialize(url, project)
        @connection = GitHub::Connection.new(url, "", project.console.err)
        @project = project
        @name = nil
      end

      def name = @name ||= (found || raise(Refusal, hidden)).fetch("full_name")

      def files = GitHub::PublishedFiles.new(@connection, name)

      def gems
        found = NewestGems.new(releases, @project.packages).to_a
        return found if found.any?

        raise Refusal, "no newest release of #{name} on GitHub has a gem; run this again after the first one that does"
      end

      private

      def releases = @connection.request("GET", "repos/#{name}/releases?per_page=100").pages(@connection).flatten

      def found = @connection.request("GET", "repos/#{@project.name}").found_json

      def hidden
        "GitHub shows nobody a repository #{@project.name}, and cutter reads releases without a token, so it can't " \
          "set up a private one; #{GUIDE} has the steps for that"
      end
    end
  end
end
