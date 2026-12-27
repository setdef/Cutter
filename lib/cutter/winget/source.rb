# frozen_string_literal: true

require_relative "about"
require_relative "assets"
require_relative "candidate"
require_relative "contents"
require_relative "unready"

module Cutter
  module WinGet
    class Source
      def initialize(connection, repository, files, tar)
        @connection = connection
        @repository = repository
        @files = files
        @tar = tar
      end

      def candidate(tag, version)
        found = @files.of(tag) || raise(Unready, "GitHub has no published release of #{tag}")
        Candidate.new(version, Assets.new(@repository, tag, found), Contents.new(@files, @tar), -> { about })
      end

      private

      def about = About.from(@connection.request("GET", "repos/#{@repository}").json)
    end
  end
end
