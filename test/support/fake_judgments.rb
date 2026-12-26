# frozen_string_literal: true

require "support/fake_past"

module FakeJudgments
  def undoes?(_later, _commit)
    # Each commit reverts whichever it names.
    true
  end

  def past(_release, _commit)
    @events << :past
    @past ||= FakePast::NONE
  end

  def since(past) = tap { @past = past }

  def pasts = @events.count(:past)
end
