# frozen_string_literal: true

require "support/invoice_repository"

module GoneChange
  # acme/invoice since v0.3.2: a change that called for 0.5.0, Cutter's version
  # commit for it, and two commits more, before the run's, whose changelog
  # calls for 0.4.0 since the change is gone.
  RELEASED = InvoiceRepository::RELEASED
  BREAKING = "b" * 40
  WROTE = "c" * 40
  AGAIN = "d" * 40
  LAST = "e" * 40

  def shas = [RELEASED, BREAKING, WROTE, AGAIN, LAST, InvoiceRepository::TAGGED]
end
