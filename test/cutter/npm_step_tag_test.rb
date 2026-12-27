# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepTagTest < NpmTestCase
  def test_takes_a_pre_release_for_beta
    assert_equal "beta", tag_of("2.0.0-beta.1")
  end

  def test_leaves_latest_where_it_is_for_a_patch_of_an_older_line
    npm_with(held: { MAIN => { "0.0.0-setup" => "a", "1.1.0" => "b" } })

    assert_equal "release-1.0", tag_of("1.0.1")
  end

  private

  def tag_of(version)
    published({ "invoice.tgz" => TARBALL.call(MAIN, version) }, { "" => "v#{version}" }).last.split.last
  end
end
