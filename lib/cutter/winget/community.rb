# frozen_string_literal: true

require "uri"
require_relative "catalog"
require_relative "request"
require_relative "shelf"

module Cutter
  module WinGet
    class Community
      REPOSITORY = "microsoft/winget-pkgs"
      TRUNK = "master"

      def initialize(connection)
        @connection = connection
        @pulls = "repos/#{REPOSITORY}/pulls"
      end

      def catalog = Catalog.new(Shelf.new(@connection, REPOSITORY, TRUNK))

      def request(head) = listed(head, "open").first&.then { read(it) }

      def history(head) = listed(head, "all")

      def read(request) = request.with(get("/#{request.number}/files?per_page=100").map { it.fetch("filename") })

      def events(request)
        target = "repos/#{REPOSITORY}/issues/#{request.number}/events?per_page=100"
        @connection.request("GET", target).pages(@connection).flatten
      end

      def open(head, words)
        body = { **words, head:, base: TRUNK }
        Request.new(@connection.request("POST", @pulls, body:).json)
      end

      def amend(request, words)
        @connection.request("PATCH", "#{@pulls}/#{request.number}", body: words).check
        request
      end

      def close(request) = amend(request, { state: "closed" })

      private

      def listed(head, state) = get("?#{URI.encode_www_form(state:, base: TRUNK, head:)}").map { Request.new(it) }

      def get(target) = @connection.request("GET", "#{@pulls}#{target}").json
    end
  end
end
