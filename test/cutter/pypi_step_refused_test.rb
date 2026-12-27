# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepRefusedTest < PyPITestCase
  TOO_LARGE = "PyPI didn't take #{MAC}: 400 File too large.".freeze

  def test_holds_every_other_wheel_back_when_pypi_refuses_the_largest
    pypi_with(said: { "publish #{MAC}" => TOO_LARGE })
    publish

    assert_equal ["#{MAC} with #{TOKEN}"], pypi.published
    assert_equal [TOO_LARGE, *[LINUX, WINDOWS].map { held(it) }], warnings
  end

  def test_goes_on_after_a_later_wheel_fails
    pypi_with(said: { "publish #{LINUX}" => "PyPI didn't take #{LINUX}: 503" })
    publish

    assert_equal [3, ["PyPI didn't take #{LINUX}: 503"]], [pypi.published.size, warnings]
  end

  def test_uploads_nothing_when_pypi_doesnt_trust_the_workflow
    pypi_with(said: { "token" => "PyPI answered 422" })
    publish

    assert_equal [[], ["PyPI answered 422"]], [pypi.published, warnings]
  end

  def test_uploads_nothing_when_pypi_has_another_file_under_a_wheels_name
    pypi_with(held: { "invoice" => { LINUX => "0" } })
    publish

    assert_equal [[], ["PyPI has another file as #{LINUX}, and takes a file name only once"]],
                 [pypi.published, warnings]
  end

  private

  def held(wheel) = "Cutter held back #{wheel}, so that nobody finds the version for some platforms alone"
end
