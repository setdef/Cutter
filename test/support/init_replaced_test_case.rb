# frozen_string_literal: true

require "support/init_workflows_test_case"

# A settings file that init --force writes over, which holds a backport policy.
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
