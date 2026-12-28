# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountPlanTest < NpmChannelTestCase
  def test_names_the_repository_and_the_workflow_that_npm_compares
    npm_has("invoice" => nil)

    assert_equal "acme/invoice and its workflow ci.yml", plan("invoice").project
  end

  def test_says_what_it_will_do_with_each_package
    npm_has("invoice" => nil, "receipt" => "1.0.0")
    built({ name: "invoice" })

    assert_equal([["environment npm", "make it, for runs of trunk, release/*, v* alone"],
                  ["invoice", "publish 0.4.0, and have npm trust ci.yml to publish the next ones"],
                  ["receipt", "have npm trust ci.yml to publish it"]],
                 plan("invoice", "receipt").tasks.map { [it.package, it.todo] })
  end

  def test_says_no_version_of_a_package_that_the_run_didnt_build
    npm_has("invoice" => nil)
    built({ name: "receipt" })

    assert_equal "publish its first version, and have npm trust ci.yml to publish the next ones",
                 plan("invoice").tasks.last.todo
  end

  def test_takes_a_private_repositorys_name_from_the_clone_and_says_so
    stand_in.on("GET /repos/ACME/invoice", {}, 404)
    npm_has("invoice" => nil)

    assert_equal "ACME/invoice and its workflow ci.yml", plan("invoice").project
    assert_includes log.string, format(Cutter::CommandLine::RepositoryName::UNSEEN, "npm")
  end

  def test_stops_when_a_request_for_the_plan_fails
    stand_in.on("GET /invoice/latest", {}, 503)

    assert_equal "npm answered 503 to GET /invoice/latest",
                 assert_raises(Cutter::CommandLine::Refusal) { plan("invoice") }.message
  end
end
