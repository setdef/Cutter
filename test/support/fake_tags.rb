# frozen_string_literal: true

module FakeTags
  # A FakeGitHub records each annotated tag it was asked to create as one of
  # these, with the token that asked: `:run` or `:app`.
  Created = Data.define(:tag, :commit, :token)

  def create_tag(tag, commit)
    raise Cutter::GitHub::Error.answered("POST /repos/acme/invoice/git/refs", 403) if refusing?

    @requests << Created.new(tag, commit, :run)
  end

  def create_tag_with_app(tag, commit)
    @requests << :minted
    @requests << Created.new(tag, commit, :app)
  end

  def release?(tag)
    @requests << :release?
    # GitHub has the release of a tag once the run publishes it, too.
    @held.releases.include?(tag) || published.map(&:tag).include?(tag)
  end

  def created = @requests.grep(Created)
end
