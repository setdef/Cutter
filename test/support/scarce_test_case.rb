# frozen_string_literal: true

require "cutter/requests_left"
require "support/untagged_packages_test_case"

class ScarceTestCase < UntaggedPackagesTestCase
  # A run to which GitHub allows a number of requests, until 08:00 UTC. A
  # release of one file may take NEEDED of them with its record, and a run
  # leaves SPARE to others.
  NEEDED = 1 + Cutter::RequestsLeft::RELEASE + Cutter::RequestsLeft::RECORD
  SPARE = Cutter::RequestsLeft::SPARE

  private

  def allow(requests) = github.allow(requests, 1_800_000_000)
end
