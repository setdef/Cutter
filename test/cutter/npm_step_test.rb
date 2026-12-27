# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepTest < NpmTestCase
  def test_publishes_every_platforms_package_before_the_main_one
    publish

    assert_equal ["#{LINUX} 0.4.0 latest", "#{MAC} 0.4.0 latest", "#{MAIN} 0.4.0 latest"], npm.published
  end

  def test_says_what_it_published_and_closes_the_releases_issue
    assert_equal [0, [LINUX, MAC, MAIN].map { "Published #{it} 0.4.0 to npm.\n" }.join], publish
    assert_equal [[], ["npm releases", "npm v0.4.0"]], [desk.concerns, desk.cleared]
  end

  def test_publishes_a_plain_package
    assert_equal ["#{MAIN} 0.4.0 latest"],
                 published({ "invoice.tgz" => TARBALL.call(MAIN, "0.4.0") })
  end

  def test_publishes_what_npm_lacks_alone_when_it_runs_again
    2.times { publish }

    assert_equal 3, npm.published.size
    assert_includes out.string, "::notice::npm has #{MAIN} 0.4.0 already, so Cutter published nothing of it"
  end

  def test_hides_every_token_in_the_jobs_log
    publish

    assert_equal ["id for npm:registry.example.com", *[LINUX, MAC, MAIN].map { "token of #{it}" }],
                 out.string.scan(/^::add-mask::(.*)$/).flatten
  end
end
