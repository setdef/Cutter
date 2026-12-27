# frozen_string_literal: true

require "tmpdir"
require_relative "../anonymous"
require_relative "../checkouts"

module Cutter
  module RecipesAccount
    class Clones
      def initialize(url, kind, log)
        @url = url
        @kind = kind
        @log = log
      end

      def with(branch, project)
        Dir.mktmpdir("cutter-recipes") do |folder|
          checkout = Checkouts.new(url: @url, folder:, credentials: Anonymous, log: @log).call(branch.to_s)
          # A repository that isn't there yet has no branch, and no recipe.
          checkout.fetch if branch
          yield @kind.shelf.call(checkout, project)
        end
      end
    end
  end
end
