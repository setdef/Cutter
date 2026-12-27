# frozen_string_literal: true

require "test_helper"
require "support/pypi_test_case"

class PyPIStepAgainTest < PyPITestCase
  def test_uploads_what_pypi_lacks_alone_when_it_runs_again
    2.times { publish }

    assert_equal [3, 1], [pypi.published.size, pypi.tokens]
    assert_includes out.string, "::notice::PyPI has #{LINUX} already, so Cutter published nothing of it"
  end
end
