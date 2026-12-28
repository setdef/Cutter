# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountFirstVersionsTest < NpmChannelTestCase
  APP = [{ name: "invoice", optionalDependencies: { "invoice-x64" => "0.4.0" } }, { name: "invoice-x64" }].freeze
  NONE = "GitHub has no release of acme/invoice yet, and npm trusts a workflow only for a package that it has; " \
         "release a version, then run this again"

  def test_publishes_the_package_that_the_run_of_the_newest_release_built
    unpublished

    assert_equal ["invoice: npm trusts ci.yml to publish it"], connect
    assert_match(%r{\Apublish /\S+/invoice\.tgz --access public --tag latest --provenance=false\z}, published.first)
    assert_match(%r{\Arun download 77 --repo acme/invoice --name npm-packages --dir }, hub.asked.grep(/download/).last)
  end

  def test_publishes_the_platforms_of_an_app_before_the_app
    npm_has("invoice" => nil, "invoice-x64" => nil)
    built(*APP)
    connect

    assert_equal(%w[invoice-x64.tgz invoice.tgz], published.map { File.basename(it.split.fetch(1)) })
  end

  def test_holds_the_app_back_when_npm_refused_a_platform
    npm_has("invoice" => nil, "invoice-x64" => nil)
    built(*APP)
    npm_says("publish" => [{ "code" => "E403", "summary" => "403 Forbidden" }, ""])

    assert_equal ["invoice-x64: npm says: 403 Forbidden",
                  "invoice: Cutter held back invoice 0.4.0, since npm doesn't have invoice-x64, which it needs"],
                 connect
  end

  def test_sends_a_scopes_package_to_npm_whatever_the_persons_settings_say
    npm_has("@acme/invoice" => nil)
    built({ name: "@acme/invoice" })
    connect

    assert_includes published.first, "--@acme:registry=#{stand_in.url}"
  end

  def test_gets_no_artifact_for_packages_that_npm_has
    npm_has("invoice" => "1.0.0")
    connect("invoice")

    assert_empty published + hub.asked.grep(/download/)
  end

  def test_publishes_no_package_that_npm_shows_only_to_some_accounts
    unpublished
    npm_says("view" => ['"invoice"'])

    assert_equal ["invoice: #{Cutter::NpmAccount::FirstVersions::RESTRICTED}"], connect
    assert_empty published
  end

  def test_publishes_nothing_when_npm_fails_to_say_whether_it_has_the_package
    unpublished
    npm_says("view" => [{ "summary" => "503 Service Unavailable" }])

    assert_equal ["invoice: npm says: 503 Service Unavailable"], connect
    assert_empty published
  end

  def test_publishes_no_package_that_states_another_repository
    unpublished(repository: "github:acme/other")

    assert_match(%r{\Ainvoice: invoice 0\.4\.0 doesn't state acme/invoice as its repository}, connect.first)
  end

  def test_says_that_the_run_built_no_package_of_a_name
    npm_has("invoice" => nil, "receipt" => nil)
    built({ name: "invoice" })

    assert_equal ["receipt: the run of your newest release built no package of that name"], connect("receipt")
  end

  def test_takes_the_run_of_a_tag_that_a_person_pushed
    unpublished
    release.out("v1.0.0", "Release 1.0.0")
    hub.say("api --method GET repos/acme/invoice/actions/runs?event=push&branch=v1.0.0",
            '{"workflow_runs":[{"id":88}]}')
    connect

    assert_includes hub.asked.grep(/download/).last, "run download 88 "
  end

  def test_stops_before_the_first_release
    hub.say("api --method GET repos/acme/invoice/releases?per_page=100", "[]")

    assert_equal NONE, refusal
  end

  def test_stops_when_the_artifact_is_gone
    assert_match(/\Acan't get the artifact npm-packages of the run that released v0\.4\.0, .*: no valid artifacts/,
                 refusal)
  end

  private

  def unpublished(**stated)
    # The run of the newest release built invoice, which npm doesn't have.
    npm_has("invoice" => nil)
    built({ name: "invoice", **stated })
  end

  def published = asked.grep(/\Apublish/)

  def refusal = assert_raises(Cutter::CommandLine::Refusal) { plan }.message
end
