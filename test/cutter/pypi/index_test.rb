# frozen_string_literal: true

require "test_helper"
require "support/pypi_index_test_case"

class PyPIIndexTest < PyPIIndexTestCase
  FILES = "GET /simple/invoice/"

  def test_gives_the_digest_of_each_file_that_pypi_has
    stand_in.on(FILES, { "files" => [{ "filename" => "invoice-0.4.0.whl", "hashes" => { "sha256" => "4f2a" } }] })

    assert_equal({ "invoice-0.4.0.whl" => "4f2a" }, index.files("invoice"))
    assert_equal "application/vnd.pypi.simple.v1+json", sent(FILES).headers["accept"]
  end

  def test_gives_nil_for_a_project_that_pypi_doesnt_have
    stand_in.says(FILES, 404, "404 Not Found")

    assert_nil index.files("invoice")
  end

  def test_refuses_an_answer_that_is_no_list
    stand_in.says(FILES, 200, "<html>Sign in to the network</html>")

    assert_refused("PyPI answered 200 to #{FILES}") { index.files("invoice") }
  end
end
