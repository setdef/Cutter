# frozen_string_literal: true

require_relative "bucket"

module Cutter
  module Scoop
    class Buckets
      def initialize(repositories, validator, folder)
        @repositories = repositories
        @validator = validator
        @folder = folder
      end

      def shelf(repository, project)
        # A run has one bucket, so its place is no part of the caller's input.
        checkout = @repositories.checkout(repository, File.join(@folder, "bucket"))
        Bucket.new(checkout, @validator, @repositories.project(project))
      end
    end
  end
end
