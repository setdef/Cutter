# frozen_string_literal: true

require "support/ci_records"

module TriedBefore
  # Trunk passed on PASSED, the commit before the one that broke it. The build
  # cop tried it again, and it passed while the other's rerun failed.
  PASSED = CIRecords.commit("reads CSV")
  TRIED = { "bisect/#{PASSED.sha}" => [CIRecords.ci_run(9, PASSED, "success")] }.freeze
  # The same, while that try still runs.
  TRYING = { "bisect/#{PASSED.sha}" => [CIRecords.ci_run(9, PASSED, nil)] }.freeze
  # What the summary says of it.
  BESIDE = "while the commit before it, #{PASSED.short}, passes test in CI run [9](#{CIRecords::PAGE}/9)".freeze
end
