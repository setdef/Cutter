# frozen_string_literal: true

require "fileutils"
require_relative "../anonymous"
require_relative "../checkouts"
require_relative "project"
require_relative "../unpublishable"

module Cutter
  module Recipes
    class Repositories
      def initialize(connection, server_url, log)
        @connection = connection
        @server_url = server_url
        @log = log
      end

      def project(name) = Project.new(about(name))

      def checkout(name, folder)
        branch = about(name).fetch("default_branch")
        FileUtils.mkdir_p(folder)
        Checkouts.new(url: "#{@server_url}/#{name}.git", folder:, credentials: Anonymous, log: @log).call(branch)
      end

      private

      def about(name)
        @connection.request("GET", "repos/#{name}").found_json ||
          raise(Unpublishable, "GitHub shows this job no repository #{name}; it has to be there, and public")
      end
    end
  end
end
