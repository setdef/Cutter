# frozen_string_literal: true

require "json"
require "cutter/pypi/index"
require "support/site_test_case"

class PyPIIndexTestCase < SiteTestCase
  private

  def index = Cutter::PyPI::Index.new(stand_in.url, log)

  def sent(line) = stand_in.requests.find { it.line == line }

  def assert_refused(message, &)
    assert_equal message, assert_raises(Cutter::PyPI::Refusal, &).message
  end
end
