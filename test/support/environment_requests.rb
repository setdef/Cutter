# frozen_string_literal: true

module EnvironmentRequests
  # What gh is asked of the environment `npm` of acme/invoice.
  ENVIRONMENT = "repos/acme/invoice/environments/npm"
  STATE = "api --method GET #{ENVIRONMENT}".freeze
  PUT = "api --method PUT #{ENVIRONMENT} --input -".freeze
  RULE = "api --method POST #{ENVIRONMENT}/deployment-branch-policies --input -".freeze
end
