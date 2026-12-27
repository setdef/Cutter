# frozen_string_literal: true

require "test_helper"
require "cutter/homebrew/description"

class HomebrewDescriptionTest < Minitest::Test
  # A project's description, and what is left of it that Homebrew's check
  # takes.
  TAKEN = {
    "Sends invoices" => "Sends invoices",
    "The fastest way to send invoices." => "Fastest way to send invoices",
    "invoice-pdf: a command line tool 🚀" => "Command-line tool",
    "Invoice PDF – makes PDFs" => "Makes PDFs",
    "Invoices for people" => "Invoices for people",
    "macOS menus, icons, etc." => "macOS menus, icons, etc.",
    "Sends \"invoices\" with \#{ink} \\ pen" => "Sends invoices with {ink} pen",
    "#1 for invoices" => "#1 for invoices",
    "invoice-pdf" => "",
    "" => ""
  }.freeze

  def test_puts_right_what_homebrew_refuses
    assert_equal(TAKEN, TAKEN.to_h { |given, _| [given, Cutter::Homebrew::Description.new(given, "invoice-pdf").to_s] })
  end

  def test_ends_at_a_whole_word_within_homebrews_limit
    { "word " * 30 => "Word#{' word' * 15}", "w" * 81 => "" }.each do |given, taken|
      assert_equal taken, Cutter::Homebrew::Description.new(given, "invoice-pdf").to_s
    end
  end
end
