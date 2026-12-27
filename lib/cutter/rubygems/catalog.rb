# frozen_string_literal: true

module Cutter
  module RubyGems
    class Catalog
      # How the name of a gem for every platform would end, if `gem build`
      # wrote that platform as it writes others.
      ANY = /-ruby(?=\.gem\z)/

      def initialize(api)
        @api = api
      end

      def files(gem)
        reply = @api.get("api/v1/versions/#{gem}.json")
        return if reply.code == "404"

        reply.granted.json.map { "#{gem}-#{it.fetch('number')}-#{it.fetch('platform')}.gem".sub(ANY, "") }
      end
    end
  end
end
