# frozen_string_literal: true

module FakeTags
  # A FakeGitHub records each annotated tag it was asked to create as one of
  # these, with the token that asked: `:run` or `:app`.
  Created = Data.define(:tag, :commit, :token)

  def create_tag(tag, commit) = @requests << Created.new(tag, commit, :run)

  def create_tag_with_app(tag, commit)
    @requests << :minted
    @requests << Created.new(tag, commit, :app)
  end

  def created = @requests.grep(Created)
end
