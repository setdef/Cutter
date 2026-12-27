# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepUnusableTest < NpmTestCase
  def test_refuses_a_package_of_another_version_or_another_repository
    built("a.tgz" => TARBALL.call(MAIN, "0.3.0"),
          "b.tgz" => TARBALL.call(MAC, "0.4.0", repository: "github:acme/other"))
    publish

    assert_equal(["#{MAIN} 0.3.0 is no package of 0.4.0",
                  "#{MAC} 0.4.0 doesn't state acme/invoice as its repository"], warnings.map { it.split(",").first })
  end

  def test_publishes_nothing_of_a_release_with_a_restricted_package
    npm_published = published(APP.merge("mac.tgz" => TARBALL.call(MAC, "0.4.0",
                                                                  publishConfig: { access: "restricted" })))

    assert_empty npm_published
    assert_equal ["#{MAC} has the access restricted in its publishConfig, so npm shows its versions to nobody " \
                  "without a login; Cutter publishes public packages alone"], warnings
  end

  def test_refuses_two_packages_of_one_name
    built("a.tgz" => TARBALL.call(MAIN, "0.4.0"), "x/b.tgz" => TARBALL.call(MAIN, "0.4.0", license: "MIT"))
    publish

    assert_equal ["the artifact npm-packages holds #{MAIN} more than once, with different files"], warnings
  end

  def test_refuses_a_symbolic_link
    folder = Struct.new(:symlink).new("invoice.tgz")

    assert_equal "the artifact npm-packages holds a symbolic link, invoice.tgz; upload the file itself",
                 assert_raises(Cutter::Npm::Unreadable) { Cutter::Npm::Artifact.new("npm-packages", folder).packages("") }
                   .message
  end

  def test_says_that_the_artifact_holds_no_package
    built({})
    publish

    assert_equal ["the artifact npm-packages holds no .tgz file of v0.4.0, or this run didn't upload it"], warnings
  end

  def test_refuses_a_tag_that_cutter_never_releases
    assert_raises(ArgumentError) { publish({ "" => "latest" }) }
  end
end
