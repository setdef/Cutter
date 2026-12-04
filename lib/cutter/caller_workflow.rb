# frozen_string_literal: true

module Cutter
  module CallerWorkflow
    def self.file(env)
      # A workflow's ref is its repository, its path, and the run's ref, such
      # as `acme/invoice/.github/workflows/ci.yml@refs/heads/trunk`.
      File.basename(env.fetch("CUTTER_WORKFLOW_REF")[/\A[^@]*/].to_s)
    end
  end
end
