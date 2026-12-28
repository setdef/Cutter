# frozen_string_literal: true

require "uri"

module Cutter
  module PyPIAccount
    class Publisher
      # The parameters of PyPI's form for a trusted publisher, and the labels
      # that a person sees beside them.
      LABELS = { "owner" => "Owner", "repository" => "Repository name", "workflow_filename" => "Workflow name",
                 "environment" => "Environment name" }.freeze
      RED = "The job in %s has no continue-on-error. When GitHub can't download Cutter's action, the\nrun is then " \
            "red, and the build cop may revert the released commit. Add the line."

      def initialize(repository, job)
        @repository = repository
        @job = job
      end

      # @dynamic repository
      attr_reader :repository

      def to_s = "#{@repository} and its workflow #{workflow}"

      def workflow = @job.workflow

      def warnings = @job.excused? ? [] : [format(RED, @job.place)]

      def query = URI.encode_www_form("provider" => "github", **fields)

      def labeled = fields.transform_keys(LABELS)

      private

      def fields
        LABELS.keys.zip([*@repository.split("/", 2), workflow, @job.environment]).to_h
              .reject { |_, value| value.to_s.empty? }
      end
    end
  end
end
