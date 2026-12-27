# frozen_string_literal: true

require "test_helper"
require "uri"
require "cutter/rubygems/publisher"

class RubyGemsPublisherTest < Minitest::Test
  # What RubyGems.org lists for the publisher of acme/invoice, with fields
  # that Cutter doesn't send.
  LISTED = { "name" => "GitHub Actions", "repository_owner" => "acme", "repository_name" => "invoice",
             "repository_owner_id" => "7", "workflow_filename" => "rubygems.yml", "environment" => nil,
             "workflow_repository_owner" => "setdef", "workflow_repository_name" => "Cutter" }.freeze
  PUBLISHER = ->(environment) { Cutter::RubyGems::Publisher.new("acme/invoice", environment) }
  FORM = ->(environment) { URI.decode_www_form(PUBLISHER.call(environment).form).to_h }

  def test_gives_the_form_with_the_repository_and_cutters_workflow
    assert_equal({ "trusted_publisher_type" => "OIDC::TrustedPublisher::GitHubAction",
                   "trusted_publisher[repository_owner]" => "acme", "trusted_publisher[repository_name]" => "invoice",
                   "trusted_publisher[workflow_filename]" => "rubygems.yml",
                   "trusted_publisher[workflow_repository_owner]" => "setdef",
                   "trusted_publisher[workflow_repository_name]" => "Cutter" }, FORM.call(""))
  end

  def test_gives_the_form_with_an_environment
    assert_equal "rubygems", FORM.call("rubygems")["trusted_publisher[environment]"]
  end

  def test_finds_itself_on_the_list_by_its_environment_too
    publishers = [{ "id" => 1, "trusted_publisher" => LISTED }]

    assert_equal([true, false], ["", "rubygems"].map { PUBLISHER.call(it).listed?(publishers) })
  end
end
