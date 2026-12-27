# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepRefusedTest < NpmTestCase
  def test_publishes_nothing_when_npm_trusts_the_workflow_for_too_few_packages
    npm_with(trusted: [LINUX])
    publish

    assert_equal [[], ["npm doesn't let ci.yml of acme/invoice publish #{MAC}, #{MAIN}, so Cutter published nothing"]],
                 [npm.published, warnings]
  end

  def test_holds_the_main_package_back_when_a_platforms_fails
    npm_with(refusals: { MAC => "npm publish failed: 403" })
    publish

    assert_equal [["#{LINUX} 0.4.0 latest", "#{MAC} 0.4.0 latest"],
                  ["npm publish failed: 403",
                   "Cutter held back #{MAIN} 0.4.0, since npm doesn't have #{MAC}, which it needs"]],
                 [npm.published, warnings]
  end

  def test_publishes_nothing_while_a_platforms_package_is_missing
    built(APP.except("mac.tgz"))
    publish

    assert_equal [[], ["#{MAIN} 0.4.0 needs #{MAC} 0.4.0, which neither the artifact nor npm has: build it in the " \
                       "same run"]], [npm.published, warnings]
  end

  def test_takes_a_platforms_package_that_npm_has_already
    npm_with(held: { MAC => { "0.4.0" => "a" } })

    assert_equal ["#{LINUX} 0.4.0 latest", "#{MAIN} 0.4.0 latest"],
                 published(APP.except("mac.tgz"))
  end

  def test_refuses_another_file_than_npm_has_under_the_version
    npm_with(held: { MAIN => { "0.4.0" => "sha512-other" } })
    publish

    assert_equal [[], ["npm has another file as #{MAIN} 0.4.0, and takes a version only once"]],
                 [npm.published, warnings]
  end
end
