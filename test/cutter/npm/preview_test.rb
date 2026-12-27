# frozen_string_literal: true

require "test_helper"
require "support/npm_preview_test_case"

class NpmPreviewTest < NpmPreviewTestCase
  def test_says_what_it_would_publish_in_which_order_and_publishes_nothing
    npm_with(held: [MAIN, LINUX, MAC].to_h { [it, { "0.3.0" => "a" }] })

    assert_equal [LINUX, MAC, MAIN].map { "Cutter would publish #{it} 0.4.0 to npm, with the tag latest." }, preview
    assert_empty npm.published
  end

  def test_says_which_packages_npm_has_already
    npm_with(held: { MAIN => { "0.4.0" => "a" } })
    built("a.tgz" => TARBALL.call(MAIN, "0.4.0"))

    assert_equal ["npm has #{MAIN} 0.4.0 already."], preview
  end

  def test_gives_the_command_for_the_packages_npm_doesnt_have
    npm_with(held: { LINUX => { "0.3.0" => "a" } })

    assert_equal "npm doesn't have #{MAC}, #{MAIN} yet. Within the 2 days before the release, run " \
                 "`cutter connect npm #{MAC} #{MAIN}`.", preview.last
  end
end
