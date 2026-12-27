# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepPackagesTest < PyPITestCase
  RELEASES = { "core/" => "core/v0.4.0", "docs/" => "docs/v1.0.0" }.freeze

  def test_publishes_each_packages_wheels_and_says_which_release_has_none
    built("core/#{LINUX}" => "a", "docs/notes.txt" => "")
    publish(RELEASES)

    assert_equal ["#{LINUX} with #{TOKEN}"], pypi.published
    assert_includes out.string, "::notice::the artifact wheels holds no .whl file of docs/v1.0.0, or this run didn't " \
                                "upload it, so Cutter published nothing of it to PyPI"
  end

  def test_holds_back_no_release_for_another
    built("core/invoice.whl" => "a", "docs/invoice_docs-1.0.0-py3-none-any.whl" => "b")
    publish(RELEASES)

    assert_equal [["Cutter can't publish `core/v0.4.0` to PyPI"], ["pypi releases", "pypi docs/v1.0.0"]],
                 [desk.concerns.map(&:title), desk.cleared]
  end

  def test_takes_the_wheels_of_a_run_for_a_tag_that_uploads_them_with_no_folder
    built(LINUX => "a")
    publish({ "core/" => "core/v0.4.0" })

    assert_equal 1, pypi.published.size
  end

  def test_takes_two_wheels_of_two_projects_in_one_release
    built(LINUX => "a", "invoice_docs-0.4.0-py3-none-any.whl" => "b")
    publish

    assert_equal [2, 1], [pypi.published.size, pypi.tokens]
  end

  def test_uploads_a_pre_release_as_python_spells_it
    built("invoice-2.0.0b1-py3-none-any.whl" => "beta")
    publish({ "" => "v2.0.0-beta.1" })

    assert_equal ["invoice-2.0.0b1-py3-none-any.whl with #{TOKEN}"], pypi.published
  end
end
