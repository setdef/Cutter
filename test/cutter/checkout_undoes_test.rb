# frozen_string_literal: true

require "test_helper"
require "support/trunk_checkout_test_case"

class CheckoutUndoesTest < TrunkCheckoutTestCase
  def test_tells_that_a_revert_undoes_the_commit
    culprit = tip
    trunk.revert(culprit)

    assert checkout.undoes?(tip, culprit)
  end

  def test_tells_that_another_commit_doesnt
    culprit = tip
    trunk.push({ "README.md" => "# Invoices\n" })

    refute checkout.undoes?(tip, culprit)
  end

  def test_raises_for_a_commit_that_git_cant_fetch
    assert_raises(Cutter::GitFailure) { checkout.undoes?(tip, "f" * 40) }
  end
end
