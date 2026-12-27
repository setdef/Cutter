# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/pypi/program"
require "cutter/pypi/wheel"
require "support/uv_script"

class PyPIProgramTest < Minitest::Test
  WHEEL = Cutter::PyPI::Wheel.new("/a/invoice.whl")
  # What uv 0.13.8 writes when a server refuses a wheel.
  REFUSED = "Uploading invoice.whl (5.5KiB)\nerror: Failed to publish `/a/invoice.whl`\n  " \
            "cause: Server returned status code 400 Bad Request. Server says: 400 File too large. Limit is 100 MB.\n"
  UNREAD = "error: Failed to publish: invoice.whl\n  cause: Failed to read metadata\n  cause: No .dist-info directory\n"

  def initialize(name)
    super
    @log = StringIO.new
    @asked = []
  end

  def test_uploads_one_wheel_with_the_token_and_no_settings_but_its_own
    assert_nil(uv { it.publish(WHEEL, "pypi-token") })
    assert_match(%r{\Apypi-token publish /a/invoice\.whl --publish-url https://example\.com/legacy/ .* --no-config },
                 @asked.first)
  end

  def test_checks_a_wheel_and_uploads_nothing
    assert_nil(uv { it.check(WHEEL) })
    assert_match(%r{\A publish --dry-run /a/invoice\.whl }, @asked.first)
  end

  def test_gives_what_the_server_said
    assert_equal "PyPI didn't take invoice.whl: 400 File too large. Limit is 100 MB.",
                 uv(status: 2, said: REFUSED) { it.publish(WHEEL, "pypi-token") }
  end

  def test_gives_the_title_of_a_page_that_the_server_said
    page = REFUSED.sub("400 File too large. Limit is 100 MB.", "<html><title>400 Too large</title>\\0</html>")

    assert_equal "PyPI didn't take invoice.whl: 400 Too large",
                 uv(status: 2, said: page) { it.publish(WHEEL, "pypi-token") }
  end

  def test_gives_the_last_cause_of_a_wheel_it_cant_read
    assert_equal "uv can't read invoice.whl: No .dist-info directory",
                 uv(status: 1, said: UNREAD) { it.check(WHEEL) }
  end

  def test_gives_the_status_when_uv_says_no_cause
    assert_equal "uv can't read invoice.whl: uv publish ended with 7", uv(status: 7) { it.check(WHEEL) }
  end

  def test_says_what_it_runs_and_shows_what_uv_writes_but_never_the_token
    uv(status: 2, said: REFUSED) { it.publish(WHEEL, "pypi-token") }

    assert_equal "Cutter: uv publish /a/invoice.whl, to https://example.com/legacy/\n#{REFUSED}", @log.string
  end

  private

  def uv(**)
    Dir.mktmpdir do |folder|
      script = UvScript.new(folder, **)
      program = Cutter::PyPI::Program.new("https://example.com/legacy/", { "PATH" => script.search_path }, @log)
      yield(program).tap { @asked = script.asked }
    end
  end
end
