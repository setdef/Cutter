# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepUnusableTest < PyPITestCase
  def test_stops_at_each_wheel_that_pypi_refuses_for_its_name
    bare = "invoice-0.4.0-py3-none-linux_x86_64.whl"
    upper = "Invoice-0.4.0-py3-none-any.whl"

    assert_stops({ LINUX => "a", bare => "b", upper => "c" },
                 "PyPI takes #{upper} only when its name starts with invoice",
                 "#{bare} is for linux_x86_64, which PyPI takes no wheel for: build it for manylinux or musllinux")
  end

  def test_stops_at_a_wheel_of_another_version
    old = "invoice-0.3.0-py3-none-any.whl"

    assert_stops({ old => "a" }, "#{old} is no wheel of 0.4.0")
  end

  def test_stops_at_a_file_that_is_named_for_no_wheel
    assert_stops({ "invoice.whl" => "a" }, "invoice.whl has no name that a wheel can have")
  end

  def test_stops_at_a_wheel_that_uv_cant_read
    pypi_with(said: { "check #{MAC}" => "uv can't read #{MAC}: no zip" })

    assert_stops(APP, "uv can't read #{MAC}: no zip")
  end

  def test_stops_at_two_files_with_one_name
    twice = "the artifact wheels holds #{LINUX} more than once, with different files"

    assert_stops({ "a/#{LINUX}" => "a", "a/b/#{LINUX}" => "b" }, twice, releases: { "a/" => "a/v0.4.0" })
  end

  def test_stops_at_an_artifact_without_a_wheel
    assert_stops({}, "the artifact wheels holds no .whl file of v0.4.0, or this run didn't upload it")
  end

  private

  def assert_stops(files, *problems, releases: { "" => "v0.4.0" })
    built(files)
    publish(releases)

    assert_equal [problems, 0], [warnings, pypi.tokens]
  end
end
