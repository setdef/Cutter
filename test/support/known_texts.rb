# frozen_string_literal: true

module KnownTexts
  def files(commit) = @texts.keys.to_h { [it, text(it, commit)] }.compact

  def known
    # What GitHub's API gives a run of a FakePast: the texts at the release and
    # at the tip.
    [@shas.first, @shas.last].map { |sha| files(sha).transform_keys { [it, sha] } }.reduce(:merge)
  end
end
