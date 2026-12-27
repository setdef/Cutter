# frozen_string_literal: true

require "test_helper"
require "cutter/winget/identifier"

class WinGetIdentifierTest < Minitest::Test
  PACKAGE = Cutter::WinGet::Identifier.new("Acme.Invoice.Beta")

  def test_names_the_folder_and_files_of_a_package
    assert_equal ["manifests/a/Acme/Invoice/Beta", "Acme.Invoice.Beta.yaml", "Acme.Invoice.Beta.locale.en-US.yaml"],
                 [PACKAGE.folder, PACKAGE.file([]), PACKAGE.file(%w[locale en-US])]
  end

  def test_reads_the_publisher_and_the_app
    assert_equal ["Acme", "Invoice Beta"], [PACKAGE.publisher, PACKAGE.app]
  end

  def test_refuses_what_is_no_identifier
    ["Invoice", "Acme.", "Acme.../x", "Acme.In voice", "Acme.Invoice\n", "#{'A' * 33}.Invoice"].each do |text|
      assert_raises(ArgumentError) { Cutter::WinGet::Identifier.new(text) }
    end
  end
end
