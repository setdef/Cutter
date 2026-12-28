# frozen_string_literal: true

module Cutter
  # Where Cutter makes a commit: a checkout of the branch, the project's
  # record-command, and the day it is made on.
  Workplace = Data.define(:checkout, :command, :date)
end
