# frozen_string_literal: true

require "test_helper"
require "cutter/files_preview"
require "cutter/pypi/channel"
require "support/pypi_test_case"

class PyPIPreviewTest < PyPITestCase
  def test_says_which_wheels_it_would_publish_and_which_pypi_has
    pypi_with(held: { "invoice" => { LINUX => "0" } })
    built(APP.except(WINDOWS))

    assert_equal ["Cutter would publish #{MAC} to PyPI.", "PyPI has #{LINUX} already."], preview
    assert_equal [[], 0], [pypi.published, pypi.tokens]
  end

  def test_gives_the_command_for_a_project_that_pypi_doesnt_have
    assert_equal "PyPI doesn't have invoice yet. Before the release, run `cutter connect pypi`.", preview.last
  end

  def test_says_which_wheel_pypi_would_refuse
    built("invoice.whl" => "a")

    assert_equal "Cutter wouldn't publish invoice.whl: invoice.whl has no name that a wheel can have.", preview.first
  end

  def test_says_that_the_artifact_holds_no_wheel
    built({})

    assert_equal ["The artifact holds nothing that Cutter would publish to PyPI."], preview
  end

  private

  def preview
    summarized do |artifact, step|
      Cutter::FilesPreview.new(Cutter::PyPI::Channel, pypi, step).show(artifact)
    end.last.lines(chomp: true)
  end
end
