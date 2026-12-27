# frozen_string_literal: true

require "test_helper"
require "support/tap_test_case"
require "support/unread_checkout"

class HomebrewTapFormulasTest < TapTestCase
  def test_puts_a_patch_of_an_older_line_in_the_formula_of_that_line_alone
    line = "Formula/invoice@1.1.rb"
    RecipeServer.serve(THERE.merge(line => InvoiceFormula::TEXT.gsub("v1.2.0", "v1.1.0"))) do |server|
      publish(server, tag: "v1.1.1")

      assert_equal [true, InvoiceFormula::TEXT],
                   [server.file(line).include?("v1.1.1"), server.file(InvoiceFormula::PATH)]
    end
  end

  def test_reads_no_formula_through_a_symbolic_link
    RecipeServer.serve(THERE) do |server|
      server.link("Formula/linked.rb", "invoice.rb")
      publish(server)

      assert_match(/\Ainvoice 1\.3\.0 </, server.log.first)
    end
  end

  def test_passes_over_a_formula_that_the_checkout_doesnt_read
    UnreadCheckout.open("linked.rb") { assert_empty Cutter::Homebrew::Tap.new(it, nil, nil).recipes }
  end
end
