# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepTest < PyPITestCase
  def test_uploads_each_wheel_the_largest_first_with_one_token
    publish

    assert_equal [MAC, LINUX, WINDOWS].map { "#{it} with #{TOKEN}" }, pypi.published
  end

  def test_uploads_nothing_else_that_the_build_made
    built(APP.merge("Invoice-x86_64-linux.tar.gz" => "app", "invoice-0.4.0.tar.gz" => "sdist"))
    publish

    assert_equal 3, pypi.published.size
  end

  def test_says_what_it_published
    built(LINUX => "linux")

    assert_equal "Published #{LINUX} to PyPI.\n", publish.last
  end

  def test_closes_the_releases_issue_once_every_wheel_is_there
    publish

    assert_equal ["pypi releases", "pypi v0.4.0"], desk.cleared
  end

  def test_hides_both_tokens_in_the_jobs_log
    publish

    assert_equal ["id for pypi", TOKEN], out.string.scan(/^::add-mask::(.*)$/).flatten
  end
end
