# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsOwnedTest < RubyGemsConnectTestCase
  # What RubyGems.org lists once it trusts Cutter's workflow in acme/invoice.
  TRUSTED = [{ "id" => 1, "trusted_publisher" => {
    "repository_owner" => "acme", "repository_name" => "invoice", "workflow_filename" => "rubygems.yml",
    "workflow_repository_owner" => "setdef", "workflow_repository_name" => "Cutter", "environment" => "rubygems"
  } }].freeze

  def setup
    super
    site.on(ConnectedSite::VERSIONS, [{ "number" => "0.1.0", "platform" => "ruby" }])
  end

  def test_publishes_only_the_files_that_rubygems_lacks
    site.release("invoice-0.1.0.gem" => "gem bytes", "invoice-0.1.0-java.gem" => "java bytes")

    assert_includes connect.out, "  invoice               publish invoice-0.1.0-java.gem, and have"
    assert_equal ["java bytes"], site.bodies(ConnectedSite::PUSH)
  end

  def test_holds_the_gem_for_every_platform_back_for_a_listed_gem_of_another_version
    site.on(ConnectedSite::VERSIONS, [{ "number" => "0.0.9", "platform" => "java" }])
    site.release("invoice-0.1.0.gem" => "gem bytes", "invoice-0.0.9-java.gem" => "java bytes")
    connect

    assert_empty site.bodies(ConnectedSite::PUSH)
  end

  def test_changes_nothing_when_the_gem_is_set_up
    site.on("GET /api/v1/gems/invoice/trusted_publishers", TRUSTED)

    assert_equal [0, [ConnectedSite::KEY]], [connect.status, site.posts]
  end

  def test_trusts_the_repository_by_the_name_github_gives_it
    connect

    assert_includes site.bodies(ConnectedSite::TRUST).first, "repository_owner%5D=acme"
  end
end
