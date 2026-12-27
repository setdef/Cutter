# frozen_string_literal: true

require "test_helper"
require "support/npm_preview_test_case"

class NpmPreviewUnusableTest < NpmPreviewTestCase
  def test_says_that_it_never_releases_a_version_of_another_form
    built("a.tgz" => TARBALL.call(MAIN, "0.4.0-dev"))

    assert_equal "Cutter wouldn't publish #{MAIN} 0.4.0-dev, a version it never releases.", preview.first
  end

  def test_says_that_the_artifact_holds_no_package
    built({})

    assert_equal [Cutter::Npm::Preview::EMPTY], preview
  end

  def test_says_which_platforms_package_is_missing
    built(APP.except("mac.tgz"))

    assert_includes preview, "#{MAIN} 0.4.0 needs #{MAC} 0.4.0, which neither the artifact nor npm has: build it in " \
                             "the same run"
  end

  def test_says_that_it_wouldnt_publish_a_restricted_package
    built("a.tgz" => TARBALL.call(MAIN, "0.4.0", publishConfig: { access: "restricted" }))

    assert_equal(["#{MAIN} has the access restricted in its publishConfig"], preview.map { it.split(",").first })
  end

  def test_says_what_keeps_it_from_telling
    built("a.tgz" => "no tar")

    assert_equal ["Cutter can't tell what it would publish to npm: a.tgz is no gzipped tar"], preview
  end
end
