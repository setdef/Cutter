# frozen_string_literal: true

require_relative "repository_path"

module Cutter
  module GitHub
    module LineTips
      HEADS = "refs/heads/"

      def line_tips(prefix)
        path = "#{repository}/git/matching-refs/#{RepositoryPath.new("heads/#{prefix}release")}/?per_page=100"
        refs = connection.request("GET", path).pages(connection).flatten
        refs.to_h { [it.fetch("ref").delete_prefix(HEADS), it.fetch("object").fetch("sha")] }
      end
    end
  end
end
