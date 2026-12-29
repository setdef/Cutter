# frozen_string_literal: true

require_relative "gh"

module Cutter
  module RecipesAccount
    class GhReader
      BYTES = "Accept: application/octet-stream"
      # The most that GitHub lists on a page, which each list is asked for.
      FULL = 100

      def initialize(hub)
        @gh = hub
      end

      def request(method, path, body: nil) = @gh.api(method, path, body)

      def list(path, page = 1)
        listed = request("GET", page == 1 ? path : "#{path}&page=#{page}").json
        listed.size < FULL ? listed : listed + list(path, page + 1)
      end

      def download(url) = @gh.run(["api", "--header", BYTES, url], limit: Gh::DOWNLOAD).bytes
    end
  end
end
