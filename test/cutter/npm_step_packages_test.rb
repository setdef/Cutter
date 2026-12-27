# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepPackagesTest < NpmTestCase
  TWO = { "invoice/" => "invoice/v0.4.0", "receipt/" => "receipt/v1.0.0" }.freeze

  def test_publishes_each_release_from_the_folder_of_its_tag_prefix
    built("invoice/a.tgz" => TARBALL.call(MAIN, "0.4.0"), "receipt/a.tgz" => TARBALL.call(LINUX, "1.0.0"))
    publish(TWO)

    assert_equal ["#{MAIN} 0.4.0 latest", "#{LINUX} 1.0.0 latest"], npm.published
  end

  def test_files_no_issue_for_a_release_with_no_npm_package
    built("invoice/a.tgz" => TARBALL.call(MAIN, "0.4.0"))
    publish(TWO)

    assert_equal [[], ["npm releases", "npm invoice/v0.4.0", "npm receipt/v1.0.0"]], [desk.concerns, desk.cleared]
    assert_includes out.string, "::notice::the artifact npm-packages holds no .tgz file of receipt/v1.0.0"
  end

  def test_takes_a_file_in_no_folder_for_the_one_release
    built("a.tgz" => TARBALL.call(MAIN, "0.4.0"))

    assert_equal [0, "Published #{MAIN} 0.4.0 to npm.\n"], publish({ "invoice/" => "invoice/v0.4.0" })
  end

  def test_takes_one_of_the_same_package_that_several_builds_wrote
    main = TARBALL.call(MAIN, "0.4.0")

    assert_equal ["#{MAIN} 0.4.0 latest"],
                 published({ "linux/main.tgz" => main, "mac/main.tgz" => main })
  end
end
