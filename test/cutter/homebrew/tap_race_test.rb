# frozen_string_literal: true

require "test_helper"
require "support/tap_test_case"

class HomebrewTapRaceTest < TapTestCase
  class Hurried
    def initialize(server, times)
      # Someone who pushes to the tap right before each of Cutter's first
      # pushes.
      @server = server
      @pushes = Array.new(times) { "push #{it}" }
    end

    def with(&)
      text = @pushes.shift
      @server.push({ "Formula/billing.rb" => text }) if text
      Cutter::Anonymous.with(&)
    end
  end

  def test_keeps_what_someone_else_pushes_at_the_same_time
    RecipeServer.serve(THERE) do |server|
      publish(server, key: Hurried.new(server, 2))

      assert_equal ["push 1", "invoice 1.3.0"], [server.file("Formula/billing.rb"), server.log.first[/\A[^<]+\b/]]
    end
  end

  def test_files_an_issue_when_someone_else_is_faster_each_time
    RecipeServer.serve(THERE) do |server|
      publish(server, key: Hurried.new(server, 3))

      assert_equal InvoiceFormula::TEXT, server.file(InvoiceFormula::PATH)
    end
    assert_equal ["Cutter can't publish v1.3.0 to Homebrew: acme/shelf moved under every try to push to it"],
                 ran.warnings
  end

  def test_puts_a_formula_whose_every_fault_is_in_the_one_there_too
    faults = ->(_text) { ["old fault"] }
    RecipeServer.serve(THERE) do |server|
      publish(server, faults:)

      assert_includes server.file(InvoiceFormula::PATH), "v1.3.0"
    end
  end
end
