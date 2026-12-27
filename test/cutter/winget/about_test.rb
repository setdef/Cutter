# frozen_string_literal: true

require "test_helper"
require "cutter/winget/about"

class WinGetAboutTest < Minitest::Test
  FIELDS = lambda do |more|
    Cutter::WinGet::About.from({ "html_url" => "https://github.com/acme/invoice", "description" => "Prints invoices",
                                 "license" => { "spdx_id" => "MIT" }, **more }).to_h
  end
  LICENSELESS = "GitHub finds no license in https://github.com/acme/invoice, and WinGet asks for one"

  def test_says_what_github_says_of_the_repository
    assert_equal({ "PackageUrl" => "https://github.com/acme/invoice", "License" => "MIT",
                   "ShortDescription" => "Prints invoices" }, FIELDS.call({}))
  end

  def test_refuses_a_repository_without_a_license_that_has_a_name
    [nil, { "spdx_id" => "NOASSERTION" }].each { |license| assert_equal LICENSELESS, refusal("license" => license) }
  end

  def test_refuses_a_repository_with_no_description
    assert_equal "https://github.com/acme/invoice has no description of 3 to 256 characters, which WinGet shows people",
                 refusal("description" => nil)
  end

  private

  def refusal(more) = assert_raises(Cutter::WinGet::Unready) { FIELDS.call(more) }.message
end
