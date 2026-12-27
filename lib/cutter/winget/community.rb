# frozen_string_literal: true

require "uri"
require_relative "../version"
require_relative "request"
require_relative "shelf"

module Cutter
  module WinGet
    class Community
      REPOSITORY = "microsoft/winget-pkgs"
      TRUNK = "master"
      # The versions that a tag of Cutter's may have. A package may have
      # others, from before its project used Cutter.
      VERSION = /\A\d+\.\d+\.\d+\z/

      def initialize(connection)
        @connection = connection
        @pulls = "repos/#{REPOSITORY}/pulls"
        @shelf = Shelf.new(connection, REPOSITORY, TRUNK)
      end

      def versions(identifier)
        folders = @shelf.list(identifier.folder).select { it["type"] == "dir" }.map { it.fetch("name") }
        folders.grep(VERSION).map { Version.parse(it) }
      end

      def manifests(identifier, version)
        @shelf.texts(@shelf.list("#{identifier.folder}/#{version}").map { it.fetch("path") }.grep(/\.yaml\z/))
      end

      def request(account, branch)
        query = URI.encode_www_form(state: "open", base: TRUNK, head: "#{account}:#{branch}")
        found = get("?#{query}").first
        Request.new(found, get("/#{found.fetch('number')}/files?per_page=100").map { it.fetch("filename") }) if found
      end

      def open(account, branch, words)
        body = { **words, head: "#{account}:#{branch}", base: TRUNK }
        Request.new(@connection.request("POST", @pulls, body:).json, [])
      end

      def amend(request, words)
        @connection.request("PATCH", "#{@pulls}/#{request.number}", body: words).check
        request
      end

      def close(request) = amend(request, { state: "closed" })

      private

      def get(target) = @connection.request("GET", "#{@pulls}#{target}").json
    end
  end
end
