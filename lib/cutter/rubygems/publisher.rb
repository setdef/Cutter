# frozen_string_literal: true

require "uri"

module Cutter
  module RubyGems
    class Publisher
      TYPE = "OIDC::TrustedPublisher::GitHubAction"
      # The workflow that runs the job, which RubyGems.org matches, is
      # Cutter's, not the caller's.
      WORKFLOW = { "workflow_filename" => "rubygems.yml", "workflow_repository_owner" => "setdef",
                   "workflow_repository_name" => "Cutter" }.freeze

      def initialize(repository, environment)
        owner, name = repository.split("/", 2)
        @fields = { "repository_owner" => owner, "repository_name" => name, **WORKFLOW,
                    "environment" => (environment unless environment.empty?) }
      end

      def listed?(publishers)
        # RubyGems.org lists more fields than a publisher is told apart by.
        publishers.any? { @fields <= it.fetch("trusted_publisher") }
      end

      def form
        fields = @fields.compact.transform_keys { "trusted_publisher[#{it}]" }
        URI.encode_www_form({ "trusted_publisher_type" => TYPE, **fields })
      end
    end
  end
end
