# frozen_string_literal: true

require "test_helper"
require "support/reading_test_case"

class RecipesReadingTest < ReadingTestCase
  LIST = "repos/acme/invoice/releases?per_page=100"

  def test_reads_a_list_to_its_last_page
    { "" => [1] * 100, "&page=2" => [2] * 100, "&page=3" => [3] }.each do |page, items|
      github.on("GET /#{LIST}#{page}", items)
    end

    assert_equal [1, 2, 3], reading.list(LIST).uniq
  end

  def test_gets_a_files_bytes_as_they_are
    # A line's end that Windows would change, and bytes that no text has.
    bytes = [0x1F, 0x8B, 13, 10, 0xFF, 10].pack("C*")
    github.raw("GET /assets/1", bytes)

    assert_equal bytes, reading.download("#{github.url}/assets/1")
  end

  def test_gives_the_reason_of_gh_for_a_file_that_it_cant_get
    assert_equal "gh: Refused (HTTP 404)",
                 assert_raises(Cutter::Unpublishable) { reading.download("#{github.url}/assets/1") }.message
  end
end
