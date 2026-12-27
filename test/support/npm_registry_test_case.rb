# frozen_string_literal: true

require "cutter/npm/registry"
require "support/site_test_case"

class NpmRegistryTestCase < SiteTestCase
  EXCHANGE = "POST /-/npm/v1/oidc/token/exchange/package/@acme%2finvoice"

  private

  def registry = Cutter::Npm::Registry.new(stand_in.url, log)
end
