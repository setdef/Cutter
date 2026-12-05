# frozen_string_literal: true

require "support/init_workflows_test_case"

class InitReplacedTestCase < InitWorkflowsTestCase
  BACKPORTS = <<~YAML
    backports:
      fixed:
        - newest-minors: 1
      security:
        - newest-majors: 2
        - released-within-days: 365
      end-of-life:
        release/1.0: "2027-06-30"
  YAML

  # Packages with version files, of which a packages input keeps one.
  PACKAGE_FILES = <<~YAML
    packages:
      - prefix: invoice/
        changelog: gems/invoice/CHANGELOG.md
        version-files: [{path: lib/invoice/version.rb, kind: version.rb}]
      - prefix: ledger/
        changelog: gems/ledger/CHANGELOG.md
        version-files: [{path: VERSION, before: "", after: ""}]
  YAML

  # The same policy, as init writes every string.
  KEPT = <<~YAML
    backports:
      fixed:
        - newest-minors: 1
      security:
        - newest-majors: 2
        - released-within-days: 365
      end-of-life:
        release/1.0: "2027-06-30"
  YAML
end
