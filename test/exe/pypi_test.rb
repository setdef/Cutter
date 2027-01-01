# frozen_string_literal: true

require "test_helper"
require "cutter/pypi/unready"
require "cutter/releases_output"
require "support/pypi_run"

class PyPIExeTest < Minitest::Test
  RUN = PyPIRun.run

  def test_publishes_the_releases_wheel_with_the_token_that_pypi_gives
    assert_equal [0, "Published #{PyPIRun::WHEEL} to PyPI.\n"], RUN.ended
    assert_equal(["pypi.token publish"], RUN.uploads.map { it[/\A\S+ publish/] })
  end

  def test_never_writes_a_token_but_to_mask_it
    written = RUN.output.lines.reject { it.start_with?("::add-mask::") }.join

    assert_empty(%w[run-token request-token id.token pypi.token].select { written.include?(it) })
    assert_equal ["::add-mask::id.token\n", "::add-mask::pypi.token\n"], RUN.out.lines.grep(/add-mask/)
  end

  def test_says_what_it_would_publish_in_a_run_that_released_nothing
    status, summary, asked = PyPIRun.run({ "CUTTER_RELEASES" => "{}" }).to_h.values_at(:status, :summary, :asked)

    assert_equal [0, []], [status, asked]
    assert_includes summary, "Cutter would publish #{PyPIRun::WHEEL} to PyPI.\n"
  end

  def test_publishes_nothing_of_a_download_that_failed_partway
    assert_equal [0, []], PyPIRun.run({ "CUTTER_ARTIFACT_DOWNLOAD" => "failure" }).published
  end

  def test_gives_the_failed_download_as_the_reason
    assert_warns "Cutter can't publish v0.4.0 to PyPI: the artifact wheels could not be downloaded from this run",
                 "CUTTER_ARTIFACT_DOWNLOAD" => "failure"
  end

  def test_says_that_it_couldnt_download_what_it_would_publish
    run = PyPIRun.run({ "CUTTER_ARTIFACT_DOWNLOAD" => "failure", "CUTTER_RELEASES" => "{}" })

    assert_includes run.output, "Cutter can't tell what it would publish to PyPI: the artifact wheels could not be " \
                                "downloaded from this run"
  end

  def test_warns_of_a_releases_input_it_cant_read
    assert_warns Cutter::ReleasesOutput::UNREAD, "CUTTER_RELEASES" => "[]"
  end

  def test_warns_when_uv_could_not_be_downloaded
    assert_warns "Cutter can't publish v0.4.0 to PyPI: #{Cutter::PyPI::Unready::UVLESS}", "CUTTER_UV" => "failure"
  end

  private

  def assert_warns(message, variables)
    assert_equal [0, "::warning::#{message}\n"], PyPIRun.run(variables).to_h.values_at(:status, :out)
  end
end
